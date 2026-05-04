// ============================================================
//  lib/services/trading_provider.dart  (API Integrated version)
// ============================================================

import 'package:flutter/material.dart';
import '../models/models.dart';
import 'mock_data.dart';
import 'crypto_service.dart';
import 'stock_service.dart';
import 'forex_service.dart';
import 'news_service.dart';
import 'dart:async';

enum LoadState { idle, loading, success, error }

class TradingProvider extends ChangeNotifier {
  final _cryptoSvc = CryptoService();
  final _stockSvc  = StockService();
  final _forexSvc  = ForexService();
  final _newsSvc   = NewsService();

  List<Asset>       _assets       = [];
  List<Position>    _portfolio    = [];
  List<Order>       _orders       = [];
  List<NewsArticle> _news         = [];
  List<String>      _watchlistIds = [];
  User?             _user;
  Map<String, dynamic> _globalData = {};

  LoadState _loadState    = LoadState.idle;
  String    _errorMessage = '';
  String    _selectedTab  = 'all';
  Timer?    _refreshTimer;
  bool      _isLive       = false;

  List<Asset>       get assets       => _assets;
  List<Position>    get portfolio    => _portfolio;
  List<Order>       get orders       => _orders;
  List<NewsArticle> get news         => _news;
  User?             get user         => _user;
  LoadState         get loadState    => _loadState;
  String            get errorMessage => _errorMessage;
  bool              get isLoading    => _loadState == LoadState.loading;
  bool              get isLive       => _isLive;
  String            get selectedTab  => _selectedTab;
  Map<String, dynamic> get globalData => _globalData;

  List<Asset> get cryptoAssets    => _assets.where((a) => a.type == 'crypto').toList();
  List<Asset> get stockAssets     => _assets.where((a) => a.type == 'stock').toList();
  List<Asset> get forexAssets     => _assets.where((a) => a.type == 'forex').toList();
  List<Asset> get watchlistAssets => _assets.where((a) => _watchlistIds.contains(a.id)).toList();

  List<Asset> get filteredAssets {
    switch (_selectedTab) {
      case 'crypto': return cryptoAssets;
      case 'stocks': return stockAssets;
      case 'forex':  return forexAssets;
      default:       return _assets;
    }
  }

  double get totalPortfolioValue => _portfolio.fold(0, (s, p) => s + p.currentValue);
  double get totalInvested       => _portfolio.fold(0, (s, p) => s + p.investedValue);
  double get totalPnL            => totalPortfolioValue - totalInvested;
  double get totalPnLPercent     => totalInvested > 0 ? (totalPnL / totalInvested) * 100 : 0;
  bool   get isPortfolioPositive => totalPnL >= 0;

  Future<void> initialize() async {
    _loadState    = LoadState.loading;
    _user         = MockDataService.getUser();
    _portfolio    = MockDataService.getPortfolio();
    _orders       = MockDataService.getOrders();
    _watchlistIds = MockDataService.getWatchlistIds();
    notifyListeners();
    await _fetchAllData();
    _startAutoRefresh();
  }

  Future<void> _fetchAllData() async {
    try {
      final results = await Future.wait([
        _cryptoSvc.fetchAllCrypto(),
        _stockSvc.fetchAllStocks(),
        _forexSvc.fetchAllForex(),
        _newsSvc.fetchNews(),
        _cryptoSvc.fetchGlobalData(),
      ]);

      final cryptos = results[0] as List<Asset>;
      final stocks  = results[1] as List<Asset>;
      final forex   = results[2] as List<Asset>;
      _news         = results[3] as List<NewsArticle>;
      _globalData   = results[4] as Map<String, dynamic>;

      _assets    = [...cryptos, ...stocks, ...forex];
      _isLive    = cryptos.isNotEmpty;
      _loadState = LoadState.success;
      _errorMessage = '';
      _syncPortfolioPrices();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      if (_assets.isEmpty) {
        _assets    = MockDataService.getAssets();
        _news      = MockDataService.getNews();
        _loadState = LoadState.success;
      } else {
        _loadState = LoadState.error;
      }
      notifyListeners();
    }
  }

  Future<void> refreshPrices() async {
    try {
      final cryptos = await _cryptoSvc.fetchAllCrypto();
      if (cryptos.isNotEmpty) {
        _assets = [...cryptos, ...stockAssets, ...forexAssets];
        _isLive = true;
        _syncPortfolioPrices();
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<List<double>> fetchChartData(String assetId, String assetType, String period) async {
    try {
      if (assetType == 'crypto') return await _cryptoSvc.fetchChartData(assetId, period);
      if (assetType == 'stock')  return await _stockSvc.fetchStockChart(assetId.toUpperCase(), period);
    } catch (_) {}
    return MockDataService.getChartData(assetId, period);
  }

  Future<ConversionResult?> convertCurrency({required String from, required String to, required double amount}) async {
    return _forexSvc.convert(from: from, to: to, amount: amount);
  }

  Future<List<Map<String, String>>> searchStocks(String query) async {
    return _stockSvc.searchStocks(query);
  }

  void _startAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 60), (_) => refreshPrices());
  }

  void _syncPortfolioPrices() {
    if (_assets.isEmpty || _portfolio.isEmpty) return;
    final priceMap = {for (final a in _assets) a.id: a};
    _portfolio = _portfolio.map((pos) {
      final live = priceMap[pos.asset.id];
      if (live == null) return pos;
      return Position(asset: live, quantity: pos.quantity, avgBuyPrice: pos.avgBuyPrice);
    }).toList();
  }

  void setTab(String tab) { _selectedTab = tab; notifyListeners(); }

  bool isInWatchlist(String assetId) => _watchlistIds.contains(assetId);

  void toggleWatchlist(String assetId) {
    if (_watchlistIds.contains(assetId)) {
      _watchlistIds.remove(assetId);
    } else {
      _watchlistIds.add(assetId);
    }
    notifyListeners();
  }

  void placeOrder({required Asset asset, required String type, required String orderType, required double quantity, required double price}) {
    _orders.insert(0, Order(
      id: 'o${DateTime.now().millisecondsSinceEpoch}',
      asset: asset, type: type, orderType: orderType,
      quantity: quantity, price: price,
      status: orderType == 'market' ? 'filled' : 'pending',
      timestamp: DateTime.now(),
    ));
    notifyListeners();
  }

  Future<void> manualRefresh() async {
    _loadState = LoadState.loading;
    notifyListeners();
    await _fetchAllData();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }
}
