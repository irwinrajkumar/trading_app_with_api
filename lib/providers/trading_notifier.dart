// ============================================================
//  lib/providers/trading_notifier.dart  (Riverpod version)
// ============================================================

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/mock_data.dart';
import '../services/crypto_service.dart';
import '../services/stock_service.dart';
import '../services/forex_service.dart';
import '../services/news_service.dart';

enum LoadState { idle, loading, success, error }

class TradingState {
  final List<Asset> assets;
  final List<Position> portfolio;
  final List<Order> orders;
  final List<NewsArticle> news;
  final List<String> watchlistIds;
  final User? user;
  final Map<String, dynamic> globalData;
  final LoadState loadState;
  final String errorMessage;
  final String selectedTab;
  final bool isLive;

  const TradingState({
    this.assets = const [],
    this.portfolio = const [],
    this.orders = const [],
    this.news = const [],
    this.watchlistIds = const [],
    this.user,
    this.globalData = const {},
    this.loadState = LoadState.idle,
    this.errorMessage = '',
    this.selectedTab = 'all',
    this.isLive = false,
  });

  bool get isLoading => loadState == LoadState.loading;

  List<Asset> get cryptoAssets =>
      assets.where((a) => a.type == 'crypto').toList();
  List<Asset> get stockAssets =>
      assets.where((a) => a.type == 'stock').toList();
  List<Asset> get forexAssets =>
      assets.where((a) => a.type == 'forex').toList();
  List<Asset> get watchlistAssets =>
      assets.where((a) => watchlistIds.contains(a.id)).toList();

  List<Asset> get filteredAssets {
    switch (selectedTab) {
      case 'crypto':
        return cryptoAssets;
      case 'stocks':
        return stockAssets;
      case 'forex':
        return forexAssets;
      default:
        return assets;
    }
  }

  double get totalPortfolioValue =>
      portfolio.fold(0, (s, p) => s + p.currentValue);
  double get totalInvested => portfolio.fold(0, (s, p) => s + p.investedValue);
  double get totalPnL => totalPortfolioValue - totalInvested;
  double get totalPnLPercent =>
      totalInvested > 0 ? (totalPnL / totalInvested) * 100 : 0;
  bool get isPortfolioPositive => totalPnL >= 0;

  TradingState copyWith({
    List<Asset>? assets,
    List<Position>? portfolio,
    List<Order>? orders,
    List<NewsArticle>? news,
    List<String>? watchlistIds,
    User? user,
    Map<String, dynamic>? globalData,
    LoadState? loadState,
    String? errorMessage,
    String? selectedTab,
    bool? isLive,
  }) {
    return TradingState(
      assets: assets ?? this.assets,
      portfolio: portfolio ?? this.portfolio,
      orders: orders ?? this.orders,
      news: news ?? this.news,
      watchlistIds: watchlistIds ?? this.watchlistIds,
      user: user ?? this.user,
      globalData: globalData ?? this.globalData,
      loadState: loadState ?? this.loadState,
      errorMessage: errorMessage ?? this.errorMessage,
      selectedTab: selectedTab ?? this.selectedTab,
      isLive: isLive ?? this.isLive,
    );
  }
}

class TradingNotifier extends Notifier<TradingState> {
  final _cryptoSvc = CryptoService();
  final _stockSvc = StockService();
  final _forexSvc = ForexService();
  final _newsSvc = NewsService();
  Timer? _refreshTimer;

  @override
  TradingState build() => const TradingState();

  Future<void> initialize() async {
    state = state.copyWith(
      loadState: LoadState.loading,
      user: MockDataService.getUser(),
      portfolio: MockDataService.getPortfolio(),
      orders: MockDataService.getOrders(),
      watchlistIds: MockDataService.getWatchlistIds(),
    );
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
      final stocks = results[1] as List<Asset>;
      final forex = results[2] as List<Asset>;
      final news = results[3] as List<NewsArticle>;
      final globalData = results[4] as Map<String, dynamic>;

      final allAssets = [...cryptos, ...stocks, ...forex];
      final updatedPortfolio = _syncPortfolioPrices(state.portfolio, allAssets);

      state = state.copyWith(
        assets: allAssets,
        news: news,
        globalData: globalData,
        isLive: cryptos.isNotEmpty,
        loadState: LoadState.success,
        errorMessage: '',
        portfolio: updatedPortfolio,
      );
    } catch (e) {
      if (state.assets.isEmpty) {
        state = state.copyWith(
          assets: MockDataService.getAssets(),
          news: MockDataService.getNews(),
          loadState: LoadState.success,
        );
      } else {
        state = state.copyWith(
          loadState: LoadState.error,
          errorMessage: e.toString(),
        );
      }
    }
  }

  Future<void> refreshPrices() async {
    try {
      final cryptos = await _cryptoSvc.fetchAllCrypto();
      if (cryptos.isNotEmpty) {
        final allAssets = [
          ...cryptos,
          ...state.stockAssets,
          ...state.forexAssets
        ];
        final updatedPortfolio =
            _syncPortfolioPrices(state.portfolio, allAssets);
        state = state.copyWith(
            assets: allAssets, isLive: true, portfolio: updatedPortfolio);
      }
    } catch (_) {}
  }

  Future<void> manualRefresh() async {
    state = state.copyWith(loadState: LoadState.loading);
    await _fetchAllData();
  }

  Future<List<double>> fetchChartData(
      String assetId, String assetType, String period) async {
    try {
      if (assetType == 'crypto')
        return await _cryptoSvc.fetchChartData(assetId, period);
      if (assetType == 'stock')
        return await _stockSvc.fetchStockChart(assetId.toUpperCase(), period);
    } catch (_) {}
    return MockDataService.getChartData(assetId, period);
  }

  Future<ConversionResult?> convertCurrency({
    required String from,
    required String to,
    required double amount,
  }) {
    return _forexSvc.convert(from: from, to: to, amount: amount);
  }

  Future<List<Map<String, String>>> searchStocks(String query) {
    return _stockSvc.searchStocks(query);
  }

  void setTab(String tab) {
    state = state.copyWith(selectedTab: tab);
  }

  bool isInWatchlist(String assetId) => state.watchlistIds.contains(assetId);

  void toggleWatchlist(String assetId) {
    final ids = List<String>.from(state.watchlistIds);
    if (ids.contains(assetId)) {
      ids.remove(assetId);
    } else {
      ids.add(assetId);
    }
    state = state.copyWith(watchlistIds: ids);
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
    state = state.copyWith(orders: [newOrder, ...state.orders]);
  }

  List<Position> _syncPortfolioPrices(
      List<Position> portfolio, List<Asset> assets) {
    if (assets.isEmpty || portfolio.isEmpty) return portfolio;
    final priceMap = {for (final a in assets) a.id: a};
    return portfolio.map((pos) {
      final live = priceMap[pos.asset.id];
      if (live == null) return pos;
      return Position(
          asset: live, quantity: pos.quantity, avgBuyPrice: pos.avgBuyPrice);
    }).toList();
  }

  void _startAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer =
        Timer.periodic(const Duration(seconds: 60), (_) => refreshPrices());
  }

  void disposeTimer() {
    _refreshTimer?.cancel();
  }
}

/// The global Riverpod provider for the trading state.
final tradingProvider = NotifierProvider<TradingNotifier, TradingState>(
  TradingNotifier.new,
);
