// ============================================================
//  lib/services/news_service.dart
//  Market news via GNews API (Free) + fallback demo news
//  Get free key: https://gnews.io/register (100 req/day free)
// ============================================================

import '../models/models.dart';
import 'api_constants.dart';
import 'http_client.dart';

class NewsService {
  static final NewsService _instance = NewsService._();
  factory NewsService() => _instance;
  NewsService._();

  final _http = TradingHttpClient();

  // ── Fetch market news ─────────────────────────────────────────
  Future<List<NewsArticle>> fetchNews({
    String category = 'all',
    String? symbol,
    int limit = 10,
  }) async {
    final query = symbol != null
        ? '$symbol stock trading'
        : _categoryQuery(category);

    try {
      // Try GNews API
      final url = '${ApiConstants.gnewsBase}'
          '?q=${Uri.encodeComponent(query)}'
          '&lang=en'
          '&country=us'
          '&max=$limit'
          '&apikey=${ApiConstants.gnewsKey}'
          '&sortby=publishedAt';

      final data = await _http.getJson(url, cacheTTL: ApiConstants.newsCacheTTL);
      final articles = (data['articles'] as List?) ?? [];

      if (articles.isNotEmpty) {
        return articles
            .map<NewsArticle>((item) => _parseGnews(item as Map))
            .toList();
      }
    } catch (_) {}

    // Fallback to curated demo news
    return _getDemoNews(category);
  }

  // ── Search news by keyword ────────────────────────────────────
  Future<List<NewsArticle>> searchNews(String query) async {
    return fetchNews(symbol: query);
  }

  // ── Parse GNews article ───────────────────────────────────────
  NewsArticle _parseGnews(Map article) {
    final title   = article['title']?.toString() ?? '';
    final summary = article['description']?.toString() ?? '';
    return NewsArticle(
      id:             article['url']?.toString().hashCode.toString() ?? '',
      title:          title,
      summary:        summary,
      source:         article['source']?['name']?.toString() ?? 'Financial News',
      imageUrl:       article['image']?.toString().isNotEmpty == true
                        ? article['image'].toString()
                        : _defaultImage(title),
      publishedAt:    DateTime.tryParse(article['publishedAt']?.toString() ?? '') ?? DateTime.now(),
      relatedSymbols: _extractSymbols(title + ' ' + summary),
      sentiment:      _detectSentiment(title + ' ' + summary),
    );
  }

  // ── Sentiment detection ───────────────────────────────────────
  String _detectSentiment(String text) {
    final lower = text.toLowerCase();
    const positiveWords = ['surge', 'jump', 'gain', 'rise', 'rally', 'bull', 'soar',
        'record', 'high', 'growth', 'profit', 'up', 'positive', 'beat', 'exceed', 'strong'];
    const negativeWords = ['fall', 'drop', 'crash', 'loss', 'bear', 'plunge', 'decline',
        'down', 'miss', 'low', 'sell', 'risk', 'fear', 'crisis', 'weak', 'slump'];
    int pos = positiveWords.where((w) => lower.contains(w)).length;
    int neg = negativeWords.where((w) => lower.contains(w)).length;
    if (pos > neg) return 'positive';
    if (neg > pos) return 'negative';
    return 'neutral';
  }

  // ── Extract related symbols from text ────────────────────────
  List<String> _extractSymbols(String text) {
    const knownSymbols = ['BTC', 'ETH', 'SOL', 'BNB', 'AAPL', 'TSLA', 'MSFT', 'NVDA', 'AMZN', 'GOOGL', 'EUR', 'GBP'];
    return knownSymbols.where((s) => text.toUpperCase().contains(s)).take(3).toList();
  }

  String _categoryQuery(String category) {
    switch (category) {
      case 'crypto':  return 'cryptocurrency bitcoin ethereum';
      case 'stocks':  return 'stock market trading wall street earnings';
      case 'forex':   return 'forex currency trading exchange rate federal reserve';
      default:        return 'financial markets trading stocks cryptocurrency';
    }
  }

  String _defaultImage(String title) {
    if (title.toLowerCase().contains('bitcoin') || title.toLowerCase().contains('crypto')) {
      return 'https://images.unsplash.com/photo-1518546305927-5a555bb7020d?w=800';
    }
    if (title.toLowerCase().contains('apple') || title.toLowerCase().contains('stock')) {
      return 'https://images.unsplash.com/photo-1611532736597-de2d4265fba3?w=800';
    }
    return 'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?w=800';
  }

  // ── Curated demo news (always works) ─────────────────────────
  List<NewsArticle> _getDemoNews(String category) => [
    NewsArticle(
      id: 'n1', title: 'Bitcoin Surges Past \$68K as ETF Inflows Hit Record High',
      summary: 'Bitcoin climbed to its highest level in weeks as spot ETF products continued to attract institutional capital, with net inflows exceeding \$500M in a single day.',
      source: 'CoinDesk', imageUrl: 'https://images.unsplash.com/photo-1518546305927-5a555bb7020d?w=800',
      publishedAt: DateTime.now().subtract(const Duration(hours: 1)),
      relatedSymbols: ['BTC', 'ETH'], sentiment: 'positive',
    ),
    NewsArticle(
      id: 'n2', title: 'Apple Reports Record Q4 Earnings, Services Revenue Up 15%',
      summary: 'Apple Inc. posted better-than-expected quarterly results, driven by strong iPhone sales in emerging markets and record services revenue.',
      source: 'Bloomberg', imageUrl: 'https://images.unsplash.com/photo-1611532736597-de2d4265fba3?w=800',
      publishedAt: DateTime.now().subtract(const Duration(hours: 3)),
      relatedSymbols: ['AAPL'], sentiment: 'positive',
    ),
    NewsArticle(
      id: 'n3', title: 'Tesla Misses Delivery Estimates for Third Consecutive Quarter',
      summary: 'Tesla delivered 435,059 vehicles in Q3, falling short of analyst estimates amid softening EV demand across key markets.',
      source: 'Reuters', imageUrl: 'https://images.unsplash.com/photo-1560958089-b8a1929cea89?w=800',
      publishedAt: DateTime.now().subtract(const Duration(hours: 6)),
      relatedSymbols: ['TSLA'], sentiment: 'negative',
    ),
    NewsArticle(
      id: 'n4', title: 'NVIDIA Announces New AI Chip, Stock Hits All-Time High',
      summary: 'NVIDIA unveiled its next-generation Blackwell Ultra architecture, promising 4x performance improvements for AI training workloads.',
      source: 'The Verge', imageUrl: 'https://images.unsplash.com/photo-1591405351990-4726e331f141?w=800',
      publishedAt: DateTime.now().subtract(const Duration(hours: 8)),
      relatedSymbols: ['NVDA'], sentiment: 'positive',
    ),
    NewsArticle(
      id: 'n5', title: 'EUR/USD Edges Higher on Softer US Jobs Data',
      summary: 'The euro gained against the dollar after US non-farm payrolls came in below expectations, raising hopes for Federal Reserve rate cuts.',
      source: 'FX Street', imageUrl: 'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?w=800',
      publishedAt: DateTime.now().subtract(const Duration(hours: 12)),
      relatedSymbols: ['EUR'], sentiment: 'neutral',
    ),
    NewsArticle(
      id: 'n6', title: 'Federal Reserve Holds Rates Steady, Signals Cuts Ahead',
      summary: 'The Federal Reserve kept interest rates unchanged but signaled potential rate cuts later in the year as inflation continues to cool.',
      source: 'WSJ', imageUrl: 'https://images.unsplash.com/photo-1579532537598-459ecdaf39cc?w=800',
      publishedAt: DateTime.now().subtract(const Duration(hours: 14)),
      relatedSymbols: ['BTC', 'AAPL'], sentiment: 'positive',
    ),
  ];
}
