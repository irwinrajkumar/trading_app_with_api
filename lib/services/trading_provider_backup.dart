import 'package:flutter/material.dart';
import '../models/models.dart';
import 'mock_data.dart';
import 'dart:async';

class TradingProvider extends ChangeNotifier {
  List<Asset> _assets = [];
  List<Position> _portfolio = [];
  List<Order> _orders = [];
  List<NewsArticle> _news = [];
  List<String> _watchlistIds = [];
  User? _user;
  bool _isLoading = true;
  String _selectedTab = 'all';
  Timer? _priceTimer;

  // Getters
  List<Asset> get assets => _assets;
  List<Asset> get cryptoAssets => _assets.where((a) => a.type == 'crypto').toList();
  List<Asset> get stockAssets => _assets.where((a) => a.type == 'stock').toList();
  List<Asset> get forexAssets => _assets.where((a) => a.type == 'forex').toList();
  List<Asset> get watchlistAssets => _assets.where((a) => _watchlistIds.contains(a.id)).toList();
  List<Position> get portfolio => _portfolio;
  List<Order> get orders => _orders;
  List<NewsArticle> get news => _news;
  User? get user => _user;
  bool get isLoading => _isLoading;
  String get selectedTab => _selectedTab;

  double get totalPortfolioValue =>
      _portfolio.fold(0, (sum, p) => sum + p.currentValue);
  double get totalInvested =>
      _portfolio.fold(0, (sum, p) => sum + p.investedValue);
  double get totalPnL => totalPortfolioValue - totalInvested;
  double get totalPnLPercent =>
      totalInvested > 0 ? (totalPnL / totalInvested) * 100 : 0;
  bool get isPortfolioPositive => totalPnL >= 0;

  List<Asset> get filteredAssets {
    switch (_selectedTab) {
      case 'crypto': return cryptoAssets;
      case 'stocks': return stockAssets;
      case 'forex': return forexAssets;
      default: return _assets;
    }
  }

  void initialize() {
    _isLoading = true;
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 800), () {
      _assets = MockDataService.getAssets();
      _portfolio = MockDataService.getPortfolio();
      _orders = MockDataService.getOrders();
      _news = MockDataService.getNews();
      _watchlistIds = MockDataService.getWatchlistIds();
      _user = MockDataService.getUser();
      _isLoading = false;
      notifyListeners();
      _startPriceUpdates();
    });
  }

  void _startPriceUpdates() {
    _priceTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _simulatePriceChanges();
    });
  }

  void _simulatePriceChanges() {
    // Price simulation - subtle random fluctuations
    notifyListeners();
  }

  void setTab(String tab) {
    _selectedTab = tab;
    notifyListeners();
  }

  bool isInWatchlist(String assetId) => _watchlistIds.contains(assetId);

  void toggleWatchlist(String assetId) {
    if (_watchlistIds.contains(assetId)) {
      _watchlistIds.remove(assetId);
    } else {
      _watchlistIds.add(assetId);
    }
    notifyListeners();
  }

  void placeOrder({
    required Asset asset,
    required String type,
    required String orderType,
    required double quantity,
    required double price,
  }) {
    final newOrder = Order(
      id: 'o${DateTime.now().millisecondsSinceEpoch}',
      asset: asset,
      type: type,
      orderType: orderType,
      quantity: quantity,
      price: price,
      status: orderType == 'market' ? 'filled' : 'pending',
      timestamp: DateTime.now(),
    );
    _orders.insert(0, newOrder);
    notifyListeners();
  }

  @override
  void dispose() {
    _priceTimer?.cancel();
    super.dispose();
  }
}
