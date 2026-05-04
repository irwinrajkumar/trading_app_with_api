// ============================================================
//  lib/services/api_constants.dart
//  All API endpoints — 100% Free, No paid keys needed
// ============================================================

class ApiConstants {
  // ── CoinGecko (Crypto) — Free, No key ───────────────────────
  static const String coinGeckoBase = 'https://api.coingecko.com/api/v3';

  // ── ExchangeRate-API (Forex) — Free, No key ─────────────────
  static const String exchangeRateBase = 'https://api.exchangerate-api.com/v4/latest';

  // ── Alpha Vantage (Stocks) — Free key from alphavantage.co ──
  // Get free key: https://www.alphavantage.co/support/#api-key
  static const String alphaVantageBase = 'https://www.alphavantage.co/query';
  static const String alphaVantageKey  = 'demo'; // Replace with your free key

  // ── GNews (Market News) — Free key from gnews.io ────────────
  // Get free key: https://gnews.io/register
  static const String gnewsBase = 'https://gnews.io/api/v4/search';
  static const String gnewsKey  = 'demo'; // Replace with your free key

  // ── Crypto IDs for CoinGecko ─────────────────────────────────
  static const String cryptoIds =
      'bitcoin,ethereum,solana,binancecoin,ripple,cardano,dogecoin,avalanche-2';

  // ── Stock symbols ────────────────────────────────────────────
  static const List<String> stockSymbols = ['AAPL', 'TSLA', 'MSFT', 'NVDA', 'AMZN', 'GOOGL'];

  // ── Cache durations ─────────────────────────────────────────
  static const Duration cryptoCacheTTL  = Duration(seconds: 60);
  static const Duration stockCacheTTL   = Duration(minutes: 5);
  static const Duration forexCacheTTL   = Duration(hours: 1);
  static const Duration newsCacheTTL    = Duration(minutes: 15);
  static const Duration chartCacheTTL   = Duration(minutes: 5);
}
