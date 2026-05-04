// ============================================================
//  lib/services/http_client.dart
//  Handles all API calls with caching + retry + error handling
// ============================================================

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});
  @override
  String toString() => 'ApiException: $message';
}

// ── In-memory cache entry ─────────────────────────────────────
class _CacheEntry {
  final dynamic data;
  final DateTime expiresAt;
  _CacheEntry({required this.data, required Duration ttl})
      : expiresAt = DateTime.now().add(ttl);
  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

// ── HTTP Client with caching ──────────────────────────────────
class TradingHttpClient {
  static final TradingHttpClient _instance = TradingHttpClient._();
  factory TradingHttpClient() => _instance;
  TradingHttpClient._();

  final _cache = <String, _CacheEntry>{};
  final _client = http.Client();

  // Fetch JSON with optional cache
  Future<dynamic> getJson(
    String url, {
    Duration? cacheTTL,
    int retries = 2,
    Map<String, String>? headers,
  }) async {
    // Check cache first
    if (cacheTTL != null) {
      final cached = _cache[url];
      if (cached != null && !cached.isExpired) {
        return cached.data;
      }
    }

    dynamic result;
    int attempt = 0;

    while (attempt <= retries) {
      try {
        final response = await _client
            .get(
              Uri.parse(url),
              headers: {
                'Accept': 'application/json',
                'User-Agent': 'TradePro/1.0',
                ...?headers,
              },
            )
            .timeout(const Duration(seconds: 12));

        if (response.statusCode == 200) {
          result = json.decode(response.body);
          // Store in cache
          if (cacheTTL != null) {
            _cache[url] = _CacheEntry(data: result, ttl: cacheTTL);
          }
          return result;
        } else if (response.statusCode == 429) {
          // Rate limited — wait and retry
          await Future.delayed(Duration(seconds: 2 * (attempt + 1)));
        } else {
          throw ApiException(
            'HTTP ${response.statusCode}: ${response.reasonPhrase}',
            statusCode: response.statusCode,
          );
        }
      } on SocketException {
        if (attempt == retries) throw const ApiException('No internet connection');
      } on HttpException catch (e) {
        if (attempt == retries) throw ApiException(e.message);
      } catch (e) {
        if (attempt == retries) throw ApiException(e.toString());
      }
      attempt++;
      await Future.delayed(Duration(seconds: attempt));
    }
    throw const ApiException('Request failed after retries');
  }

  void clearCache() => _cache.clear();
  void invalidate(String url) => _cache.remove(url);
}
