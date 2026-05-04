// ============================================================
//  lib/services/crypto_service.dart
//  Live crypto prices via CoinGecko API (Free, No key needed)
//  Docs: https://www.coingecko.com/en/api
// ============================================================

import '../models/models.dart';
import 'api_constants.dart';
import 'http_client.dart';
import 'mock_data.dart';

class CryptoService {
  static final CryptoService _instance = CryptoService._();
  factory CryptoService() => _instance;
  CryptoService._();

  final _http = TradingHttpClient();

  // ── Fetch all crypto prices ───────────────────────────────────
  Future<List<Asset>> fetchAllCrypto() async {
    try {
      final url = '${ApiConstants.coinGeckoBase}/coins/markets'
          '?vs_currency=usd'
          '&ids=${ApiConstants.cryptoIds}'
          '&order=market_cap_desc'
          '&per_page=20'
          '&sparkline=true'
          '&price_change_percentage=1h,24h,7d';

      final data = await _http.getJson(url, cacheTTL: ApiConstants.cryptoCacheTTL);
      if (data is! List) throw const ApiException('Invalid response format');

      return data.map<Asset>((coin) => _parseCoin(coin)).toList();
    } on ApiException {
      // Fallback to mock data if API fails or rate limited
      return MockDataService.getAssets().where((a) => a.type == 'crypto').toList();
    } catch (_) {
      return MockDataService.getAssets().where((a) => a.type == 'crypto').toList();
    }
  }

  // ── Fetch single coin detail ──────────────────────────────────
  Future<Map<String, dynamic>> fetchCoinDetail(String coinId) async {
    try {
      final url = '${ApiConstants.coinGeckoBase}/coins/$coinId'
          '?localization=false'
          '&tickers=false'
          '&community_data=false'
          '&developer_data=false';

      final data = await _http.getJson(url, cacheTTL: ApiConstants.cryptoCacheTTL);
      final md = (data['market_data'] as Map?) ?? {};

      return {
        'id':             data['id'],
        'symbol':         (data['symbol'] as String).toUpperCase(),
        'name':           data['name'],
        'image':          data['image']?['large'] ?? '',
        'price':          (md['current_price']?['usd'] ?? 0).toDouble(),
        'market_cap':     (md['market_cap']?['usd'] ?? 0).toDouble(),
        'rank':           data['market_cap_rank'] ?? 0,
        'volume_24h':     (md['total_volume']?['usd'] ?? 0).toDouble(),
        'change_24h':     (md['price_change_24h'] ?? 0).toDouble(),
        'change_pct_24h': (md['price_change_percentage_24h'] ?? 0).toDouble(),
        'change_pct_7d':  (md['price_change_percentage_7d'] ?? 0).toDouble(),
        'change_pct_30d': (md['price_change_percentage_30d'] ?? 0).toDouble(),
        'high_24h':       (md['high_24h']?['usd'] ?? 0).toDouble(),
        'low_24h':        (md['low_24h']?['usd'] ?? 0).toDouble(),
        'ath':            (md['ath']?['usd'] ?? 0).toDouble(),
        'atl':            (md['atl']?['usd'] ?? 0).toDouble(),
        'supply':         (md['circulating_supply'] ?? 0).toDouble(),
        'description':    _stripHtml(data['description']?['en'] ?? ''),
      };
    } catch (_) {
      return {};
    }
  }

  // ── Fetch price chart data ────────────────────────────────────
  Future<List<double>> fetchChartData(String coinId, String period) async {
    try {
      final days = _periodToDays(period);
      final url = '${ApiConstants.coinGeckoBase}/coins/$coinId/market_chart'
          '?vs_currency=usd&days=$days';

      final data = await _http.getJson(url, cacheTTL: ApiConstants.chartCacheTTL);
      final prices = (data['prices'] as List?) ?? [];
      return prices.map<double>((p) => (p[1] as num).toDouble()).toList();
    } catch (_) {
      return MockDataService.getChartData(coinId, period);
    }
  }

  // ── Fetch trending coins ──────────────────────────────────────
  Future<List<Map<String, dynamic>>> fetchTrending() async {
    try {
      final url = '${ApiConstants.coinGeckoBase}/search/trending';
      final data = await _http.getJson(url, cacheTTL: const Duration(minutes: 10));
      final coins = (data['coins'] as List?) ?? [];
      return coins.map<Map<String, dynamic>>((c) {
        final item = c['item'] as Map;
        return {
          'id':     item['id'],
          'symbol': (item['symbol'] as String).toUpperCase(),
          'name':   item['name'],
          'rank':   item['market_cap_rank'] ?? 0,
          'thumb':  item['thumb'] ?? '',
        };
      }).toList();
    } catch (_) {
      return [];
    }
  }

  // ── Global market summary ─────────────────────────────────────
  Future<Map<String, dynamic>> fetchGlobalData() async {
    try {
      final url = '${ApiConstants.coinGeckoBase}/global';
      final data = await _http.getJson(url, cacheTTL: const Duration(minutes: 5));
      final gd = (data['data'] as Map?) ?? {};
      return {
        'market_cap':       (gd['total_market_cap']?['usd'] ?? 0).toDouble(),
        'volume_24h':       (gd['total_volume']?['usd'] ?? 0).toDouble(),
        'btc_dominance':    (gd['market_cap_percentage']?['btc'] ?? 0).toDouble(),
        'eth_dominance':    (gd['market_cap_percentage']?['eth'] ?? 0).toDouble(),
        'active_cryptos':   gd['active_cryptocurrencies'] ?? 0,
        'change_pct_24h':   (gd['market_cap_change_percentage_24h_usd'] ?? 0).toDouble(),
      };
    } catch (_) {
      return {'market_cap': 0, 'btc_dominance': 0, 'change_pct_24h': 0};
    }
  }

  // ── Parsers ──────────────────────────────────────────────────
  Asset _parseCoin(Map coin) {
    final sparkRaw = (coin['sparkline_in_7d']?['price'] as List?) ?? [];
    final sparkline = sparkRaw.map<double>((v) => (v as num).toDouble()).toList();

    return Asset(
      id:            coin['id'] ?? '',
      symbol:        (coin['symbol'] as String? ?? '').toUpperCase(),
      name:          coin['name'] ?? '',
      type:          'crypto',
      price:         (coin['current_price'] as num? ?? 0).toDouble(),
      change:        (coin['price_change_24h'] as num? ?? 0).toDouble(),
      changePercent: (coin['price_change_percentage_24h'] as num? ?? 0).toDouble(),
      high24h:       (coin['high_24h'] as num? ?? 0).toDouble(),
      low24h:        (coin['low_24h'] as num? ?? 0).toDouble(),
      volume:        (coin['total_volume'] as num? ?? 0).toDouble(),
      marketCap:     (coin['market_cap'] as num? ?? 0).toDouble(),
      iconUrl:       coin['image'] ?? '',
      sparklineData: sparkline,
    );
  }

  int _periodToDays(String period) {
    switch (period) {
      case '1H': return 1;
      case '1D': return 1;
      case '1W': return 7;
      case '1M': return 30;
      case '3M': return 90;
      case '1Y': return 365;
      default:   return 7;
    }
  }

  String _stripHtml(String html) =>
      html.replaceAll(RegExp(r'<[^>]*>'), '').replaceAll('&amp;', '&');
}
