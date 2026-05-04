// ============================================================
//  lib/services/stock_service.dart
//  Live stock prices via Alpha Vantage API (Free key)
//  Get free key: https://www.alphavantage.co/support/#api-key
//  Free tier: 25 requests/day
// ============================================================

import '../models/models.dart';
import 'api_constants.dart';
import 'http_client.dart';
import 'mock_data.dart';

class StockService {
  static final StockService _instance = StockService._();
  factory StockService() => _instance;
  StockService._();

  final _http = TradingHttpClient();

  static const _stockInfo = {
    'AAPL': {'name': 'Apple Inc.',      'sector': 'Technology',     'price': 189.30},
    'TSLA': {'name': 'Tesla Inc.',      'sector': 'Automotive',     'price': 248.50},
    'MSFT': {'name': 'Microsoft Corp.', 'sector': 'Technology',     'price': 415.20},
    'NVDA': {'name': 'NVIDIA Corp.',    'sector': 'Semiconductors', 'price': 875.60},
    'AMZN': {'name': 'Amazon.com',      'sector': 'E-Commerce',     'price': 185.40},
    'GOOGL': {'name': 'Alphabet Inc.',  'sector': 'Technology',     'price': 174.80},
  };

  // ── Fetch all stocks ──────────────────────────────────────────
  Future<List<Asset>> fetchAllStocks() async {
    // Alpha Vantage free tier: 25 requests/day
    // We fetch one by one with delay to avoid rate limits
    final stocks = <Asset>[];
    for (final symbol in ApiConstants.stockSymbols) {
      final asset = await _fetchSingleStock(symbol);
      if (asset != null) stocks.add(asset);
      await Future.delayed(const Duration(milliseconds: 300));
    }
    return stocks.isNotEmpty
        ? stocks
        : MockDataService.getAssets().where((a) => a.type == 'stock').toList();
  }

  // ── Fetch single stock quote ──────────────────────────────────
  Future<Asset?> _fetchSingleStock(String symbol) async {
    try {
      final url = '${ApiConstants.alphaVantageBase}'
          '?function=GLOBAL_QUOTE'
          '&symbol=$symbol'
          '&apikey=${ApiConstants.alphaVantageKey}';

      final data = await _http.getJson(url, cacheTTL: ApiConstants.stockCacheTTL);
      final quote = (data['Global Quote'] as Map?) ?? {};

      if (quote.isEmpty || !quote.containsKey('05. price')) {
        // API limit hit — use realistic fallback
        return _mockStock(symbol);
      }

      final info = _stockInfo[symbol] ?? {};
      final price = double.tryParse(quote['05. price'] ?? '0') ?? 0;
      final change = double.tryParse(quote['09. change'] ?? '0') ?? 0;
      final changePct = double.tryParse(
              (quote['10. change percent'] ?? '0%').replaceAll('%', '')) ?? 0;

      return Asset(
        id:            symbol.toLowerCase(),
        symbol:        symbol,
        name:          info['name']?.toString() ?? symbol,
        type:          'stock',
        price:         price,
        change:        change,
        changePercent: changePct,
        high24h:       double.tryParse(quote['03. high'] ?? '0') ?? 0,
        low24h:        double.tryParse(quote['04. low'] ?? '0') ?? 0,
        volume:        double.tryParse(quote['06. volume'] ?? '0') ?? 0,
        marketCap:     0,
        iconUrl:       'https://logo.clearbit.com/${_getDomain(symbol)}',
        sparklineData: _genSparkline(price, change >= 0),
      );
    } catch (_) {
      return _mockStock(symbol);
    }
  }

  // ── Fetch stock chart (OHLCV) ─────────────────────────────────
  Future<List<double>> fetchStockChart(String symbol, String period) async {
    try {
      final fn = _periodToFunction(period);
      final url = '${ApiConstants.alphaVantageBase}'
          '?function=$fn'
          '&symbol=$symbol'
          '&outputsize=compact'
          '&apikey=${ApiConstants.alphaVantageKey}';

      final data = await _http.getJson(url, cacheTTL: ApiConstants.chartCacheTTL);

      // Find time series key
      final tsKey = (data as Map).keys.firstWhere(
          (k) => k.toString().contains('Time Series'),
          orElse: () => '');
      if (tsKey.isEmpty) return MockDataService.getChartData(symbol, period);

      final series = data[tsKey] as Map;
      final prices = series.values
          .take(60)
          .map<double>((v) => double.tryParse(v['4. close'] ?? '0') ?? 0)
          .toList()
          .reversed
          .toList();
      return prices;
    } catch (_) {
      return MockDataService.getChartData(symbol, period);
    }
  }

  // ── Search stocks ─────────────────────────────────────────────
  Future<List<Map<String, String>>> searchStocks(String query) async {
    try {
      final url = '${ApiConstants.alphaVantageBase}'
          '?function=SYMBOL_SEARCH'
          '&keywords=${Uri.encodeComponent(query)}'
          '&apikey=${ApiConstants.alphaVantageKey}';

      final data = await _http.getJson(url, cacheTTL: const Duration(hours: 1));
      final matches = (data['bestMatches'] as List?) ?? [];
      return matches.take(8).map<Map<String, String>>((m) => {
        'symbol':   m['1. symbol'] ?? '',
        'name':     m['2. name'] ?? '',
        'type':     m['3. type'] ?? '',
        'region':   m['4. region'] ?? '',
        'currency': m['8. currency'] ?? 'USD',
      }).toList();
    } catch (_) {
      return [];
    }
  }

  // ── Fallback mock stock ───────────────────────────────────────
  Asset _mockStock(String symbol) {
    final info = _stockInfo[symbol] ?? {'name': symbol, 'price': 100.0};
    final base  = (info['price'] as num).toDouble();
    final chg   = (base * 0.02 * (symbol.hashCode % 3 == 0 ? -1 : 1));
    return Asset(
      id:            symbol.toLowerCase(),
      symbol:        symbol,
      name:          info['name']?.toString() ?? symbol,
      type:          'stock',
      price:         base + chg,
      change:        chg,
      changePercent: (chg / base) * 100,
      high24h:       base + chg.abs() + 2,
      low24h:        base - 2,
      volume:        50000000,
      marketCap:     0,
      iconUrl:       'https://logo.clearbit.com/${_getDomain(symbol)}',
      sparklineData: _genSparkline(base, chg >= 0),
    );
  }

  String _getDomain(String symbol) {
    const domains = {
      'AAPL': 'apple.com', 'TSLA': 'tesla.com', 'MSFT': 'microsoft.com',
      'NVDA': 'nvidia.com', 'AMZN': 'amazon.com', 'GOOGL': 'google.com',
    };
    return domains[symbol] ?? '${symbol.toLowerCase()}.com';
  }

  String _periodToFunction(String period) {
    switch (period) {
      case '1W':
      case '1M': return 'TIME_SERIES_DAILY';
      case '3M':
      case '1Y': return 'TIME_SERIES_WEEKLY';
      default:   return 'TIME_SERIES_DAILY';
    }
  }

  List<double> _genSparkline(double base, bool up) {
    final data = <double>[];
    var cur = base * (up ? 0.96 : 1.04);
    for (int i = 0; i < 20; i++) {
      cur += (base * 0.005 * (up ? 1 : -1)) + (base * 0.008 * ((i % 3 - 1)));
      data.add(cur.clamp(0, double.infinity));
    }
    return data;
  }
}
