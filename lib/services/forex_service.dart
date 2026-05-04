// ============================================================
//  lib/services/forex_service.dart
//  Live forex rates via ExchangeRate-API (Free, No key needed)
//  Docs: https://www.exchangerate-api.com/docs/free
//  Limit: 1500 requests/month free
// ============================================================

import '../models/models.dart';
import 'api_constants.dart';
import 'http_client.dart';

class ForexService {
  static final ForexService _instance = ForexService._();
  factory ForexService() => _instance;
  ForexService._();

  final _http = TradingHttpClient();

  static const _pairInfo = {
    'EUR': {'name': 'Euro',               'flag': '🇪🇺'},
    'GBP': {'name': 'British Pound',      'flag': '🇬🇧'},
    'JPY': {'name': 'Japanese Yen',       'flag': '🇯🇵'},
    'AUD': {'name': 'Australian Dollar',  'flag': '🇦🇺'},
    'CAD': {'name': 'Canadian Dollar',    'flag': '🇨🇦'},
    'CHF': {'name': 'Swiss Franc',        'flag': '🇨🇭'},
    'INR': {'name': 'Indian Rupee',       'flag': '🇮🇳'},
    'SGD': {'name': 'Singapore Dollar',   'flag': '🇸🇬'},
    'CNY': {'name': 'Chinese Yuan',       'flag': '🇨🇳'},
    'BRL': {'name': 'Brazilian Real',     'flag': '🇧🇷'},
    'MXN': {'name': 'Mexican Peso',       'flag': '🇲🇽'},
    'NZD': {'name': 'New Zealand Dollar', 'flag': '🇳🇿'},
  };

  // ── Fetch all forex pairs (USD base) ──────────────────────────
  Future<List<Asset>> fetchAllForex() async {
    try {
      final url = '${ApiConstants.exchangeRateBase}/USD';
      final data = await _http.getJson(url, cacheTTL: ApiConstants.forexCacheTTL);
      final rates = (data['rates'] as Map?) ?? {};

      final pairs = <Asset>[];
      for (final entry in _pairInfo.entries) {
        final currency = entry.key;
        if (!rates.containsKey(currency)) continue;
        final rate     = (rates[currency] as num).toDouble();
        final price    = double.parse((1 / rate).toStringAsFixed(6));
        final info     = entry.value;
        // Simulate small realistic change (real change needs historical endpoint)
        final chgPct   = _simulateChange(currency);

        pairs.add(Asset(
          id:            'usd${currency.toLowerCase()}',
          symbol:        'USD/$currency',
          name:          '${info['name']} · ${info['flag']}',
          type:          'forex',
          price:         price,
          change:        price * chgPct / 100,
          changePercent: chgPct,
          high24h:       price * 1.005,
          low24h:        price * 0.995,
          volume:        _typicalVolume(currency),
          marketCap:     0,
          iconUrl:       '',
          sparklineData: _genSparkline(price, chgPct >= 0),
        ));
      }
      return pairs;
    } catch (_) {
      return _fallbackForex();
    }
  }

  // ── Convert currency ──────────────────────────────────────────
  Future<ConversionResult?> convert({
    required String from,
    required String to,
    required double amount,
  }) async {
    try {
      final url = '${ApiConstants.exchangeRateBase}/$from';
      final data = await _http.getJson(url, cacheTTL: ApiConstants.forexCacheTTL);
      final rates = (data['rates'] as Map?) ?? {};

      if (!rates.containsKey(to)) return null;
      final rate = (rates[to] as num).toDouble();
      return ConversionResult(
        from:      from,
        to:        to,
        rate:      rate,
        amount:    amount,
        converted: amount * rate,
        inverse:   1 / rate,
      );
    } catch (_) {
      return null;
    }
  }

  // ── Fetch all rates for a base currency ───────────────────────
  Future<Map<String, double>> fetchRates(String base) async {
    try {
      final url = '${ApiConstants.exchangeRateBase}/$base';
      final data = await _http.getJson(url, cacheTTL: ApiConstants.forexCacheTTL);
      final rawRates = (data['rates'] as Map?) ?? {};
      return rawRates.map((k, v) => MapEntry(k.toString(), (v as num).toDouble()));
    } catch (_) {
      return {};
    }
  }

  // ── Helpers ───────────────────────────────────────────────────
  double _simulateChange(String currency) {
    // Deterministic pseudo-random based on currency hash
    final seed = currency.codeUnits.fold(0, (a, b) => a + b);
    final raw  = (seed % 40 - 20) / 100; // -0.20% to +0.20%
    return double.parse(raw.toStringAsFixed(4));
  }

  double _typicalVolume(String currency) {
    const vol = {
      'EUR': 5.2e9, 'GBP': 3.1e9, 'JPY': 4.5e9, 'AUD': 2.0e9,
      'CAD': 1.8e9, 'CHF': 2.5e9, 'INR': 0.8e9, 'SGD': 0.5e9,
    };
    return vol[currency] ?? 1e9;
  }

  List<double> _genSparkline(double base, bool up) {
    final data = <double>[];
    var cur = base * (up ? 0.998 : 1.002);
    for (int i = 0; i < 20; i++) {
      cur += base * 0.001 * (up ? 1 : -1) + base * 0.0005 * ((i % 3 - 1));
      data.add(double.parse(cur.toStringAsFixed(6)));
    }
    return data;
  }

  List<Asset> _fallbackForex() {
    const pairs = {
      'EUR': 1.0892, 'GBP': 1.2645, 'JPY': 149.50,
      'AUD': 0.6520, 'CAD': 1.3580, 'INR': 83.12,
    };
    return pairs.entries.map((e) => Asset(
      id:            'usd${e.key.toLowerCase()}',
      symbol:        'USD/${e.key}',
      name:          _pairInfo[e.key]?['name'] ?? e.key,
      type:          'forex',
      price:         e.value,
      change:        0.0012,
      changePercent: 0.11,
      high24h:       e.value * 1.005,
      low24h:        e.value * 0.995,
      volume:        2e9,
      marketCap:     0,
      iconUrl:       '',
      sparklineData: _genSparkline(e.value, true),
    )).toList();
  }
}

// ── Conversion result model ───────────────────────────────────
class ConversionResult {
  final String from, to;
  final double rate, amount, converted, inverse;
  const ConversionResult({
    required this.from, required this.to,
    required this.rate, required this.amount,
    required this.converted, required this.inverse,
  });
}
