import '../models/models.dart';
import 'dart:math';

class MockDataService {
  static final Random _random = Random();

  // ─── Mock Assets ────────────────────────────────────────────────────────────
  static List<Asset> getAssets() {
    return [
      // Crypto
      Asset(
        id: 'btc', symbol: 'BTC', name: 'Bitcoin', type: 'crypto',
        price: 67842.50, change: 1523.20, changePercent: 2.30,
        high24h: 68500.00, low24h: 65200.00, volume: 28500000000,
        marketCap: 1340000000000,
        iconUrl: 'https://cryptologos.cc/logos/bitcoin-btc-logo.png',
        sparklineData: _generateSparkline(67842.50, true),
      ),
      Asset(
        id: 'eth', symbol: 'ETH', name: 'Ethereum', type: 'crypto',
        price: 3521.80, change: 87.40, changePercent: 2.55,
        high24h: 3600.00, low24h: 3380.00, volume: 15200000000,
        marketCap: 423000000000,
        iconUrl: 'https://cryptologos.cc/logos/ethereum-eth-logo.png',
        sparklineData: _generateSparkline(3521.80, true),
      ),
      Asset(
        id: 'sol', symbol: 'SOL', name: 'Solana', type: 'crypto',
        price: 182.35, change: -4.20, changePercent: -2.25,
        high24h: 192.00, low24h: 178.50, volume: 4800000000,
        marketCap: 85000000000,
        iconUrl: 'https://cryptologos.cc/logos/solana-sol-logo.png',
        sparklineData: _generateSparkline(182.35, false),
      ),
      Asset(
        id: 'bnb', symbol: 'BNB', name: 'BNB', type: 'crypto',
        price: 598.70, change: 12.30, changePercent: 2.10,
        high24h: 610.00, low24h: 580.00, volume: 2100000000,
        marketCap: 92000000000,
        iconUrl: 'https://cryptologos.cc/logos/bnb-bnb-logo.png',
        sparklineData: _generateSparkline(598.70, true),
      ),
      // Stocks
      Asset(
        id: 'aapl', symbol: 'AAPL', name: 'Apple Inc.', type: 'stock',
        price: 189.30, change: 2.45, changePercent: 1.31,
        high24h: 191.00, low24h: 186.50, volume: 58000000,
        marketCap: 2950000000000,
        iconUrl: 'https://logo.clearbit.com/apple.com',
        sparklineData: _generateSparkline(189.30, true),
      ),
      Asset(
        id: 'tsla', symbol: 'TSLA', name: 'Tesla Inc.', type: 'stock',
        price: 248.50, change: -5.30, changePercent: -2.09,
        high24h: 258.00, low24h: 245.00, volume: 112000000,
        marketCap: 791000000000,
        iconUrl: 'https://logo.clearbit.com/tesla.com',
        sparklineData: _generateSparkline(248.50, false),
      ),
      Asset(
        id: 'msft', symbol: 'MSFT', name: 'Microsoft', type: 'stock',
        price: 415.20, change: 6.80, changePercent: 1.67,
        high24h: 418.00, low24h: 408.00, volume: 22000000,
        marketCap: 3080000000000,
        iconUrl: 'https://logo.clearbit.com/microsoft.com',
        sparklineData: _generateSparkline(415.20, true),
      ),
      Asset(
        id: 'nvda', symbol: 'NVDA', name: 'NVIDIA Corp.', type: 'stock',
        price: 875.60, change: 23.40, changePercent: 2.75,
        high24h: 892.00, low24h: 850.00, volume: 45000000,
        marketCap: 2160000000000,
        iconUrl: 'https://logo.clearbit.com/nvidia.com',
        sparklineData: _generateSparkline(875.60, true),
      ),
      // Forex
      Asset(
        id: 'eurusd', symbol: 'EUR/USD', name: 'Euro / US Dollar', type: 'forex',
        price: 1.0892, change: 0.0023, changePercent: 0.21,
        high24h: 1.0920, low24h: 1.0850, volume: 5200000000,
        marketCap: 0,
        iconUrl: '',
        sparklineData: _generateSparkline(1.0892, true),
      ),
      Asset(
        id: 'gbpusd', symbol: 'GBP/USD', name: 'British Pound / USD', type: 'forex',
        price: 1.2645, change: -0.0018, changePercent: -0.14,
        high24h: 1.2690, low24h: 1.2610, volume: 3100000000,
        marketCap: 0,
        iconUrl: '',
        sparklineData: _generateSparkline(1.2645, false),
      ),
    ];
  }

  // ─── Mock Watchlist ─────────────────────────────────────────────────────────
  static List<String> getWatchlistIds() {
    return ['btc', 'eth', 'aapl', 'nvda', 'eurusd'];
  }

  // ─── Mock Portfolio ─────────────────────────────────────────────────────────
  static List<Position> getPortfolio() {
    final assets = getAssets();
    final btc = assets.firstWhere((a) => a.id == 'btc');
    final eth = assets.firstWhere((a) => a.id == 'eth');
    final aapl = assets.firstWhere((a) => a.id == 'aapl');
    final nvda = assets.firstWhere((a) => a.id == 'nvda');
    final sol = assets.firstWhere((a) => a.id == 'sol');

    return [
      Position(asset: btc, quantity: 0.5842, avgBuyPrice: 58000.00),
      Position(asset: eth, quantity: 3.25, avgBuyPrice: 2980.00),
      Position(asset: aapl, quantity: 15, avgBuyPrice: 172.50),
      Position(asset: nvda, quantity: 5, avgBuyPrice: 650.00),
      Position(asset: sol, quantity: 28.5, avgBuyPrice: 155.00),
    ];
  }

  // ─── Mock Orders ────────────────────────────────────────────────────────────
  static List<Order> getOrders() {
    final assets = getAssets();
    final btc = assets.firstWhere((a) => a.id == 'btc');
    final eth = assets.firstWhere((a) => a.id == 'eth');
    final aapl = assets.firstWhere((a) => a.id == 'aapl');

    return [
      Order(id: 'o1', asset: btc, type: 'buy', orderType: 'market',
          quantity: 0.1, price: 67842.50, status: 'filled',
          timestamp: DateTime.now().subtract(const Duration(hours: 2))),
      Order(id: 'o2', asset: eth, type: 'sell', orderType: 'limit',
          quantity: 0.5, price: 3600.00, status: 'pending',
          timestamp: DateTime.now().subtract(const Duration(hours: 5))),
      Order(id: 'o3', asset: aapl, type: 'buy', orderType: 'market',
          quantity: 5, price: 189.30, status: 'filled',
          timestamp: DateTime.now().subtract(const Duration(days: 1))),
      Order(id: 'o4', asset: btc, type: 'buy', orderType: 'limit',
          quantity: 0.25, price: 65000.00, status: 'pending',
          timestamp: DateTime.now().subtract(const Duration(days: 2))),
      Order(id: 'o5', asset: eth, type: 'buy', orderType: 'stop',
          quantity: 1.0, price: 3200.00, status: 'cancelled',
          timestamp: DateTime.now().subtract(const Duration(days: 3))),
    ];
  }

  // ─── Mock News ──────────────────────────────────────────────────────────────
  static List<NewsArticle> getNews() {
    return [
      NewsArticle(
        id: 'n1',
        title: 'Bitcoin Surges Past \$68K as ETF Inflows Hit Record High',
        summary: 'Bitcoin climbed to its highest level in weeks as spot ETF products continued to attract institutional capital, with net inflows exceeding \$500M in a single day.',
        source: 'CoinDesk',
        imageUrl: 'https://images.unsplash.com/photo-1518546305927-5a555bb7020d?w=800',
        publishedAt: DateTime.now().subtract(const Duration(hours: 1)),
        relatedSymbols: ['BTC', 'ETH'],
        sentiment: 'positive',
      ),
      NewsArticle(
        id: 'n2',
        title: 'Apple Reports Record Q4 Earnings, Services Revenue Up 15%',
        summary: 'Apple Inc. posted better-than-expected quarterly results, driven by strong iPhone sales in emerging markets and a 15% year-over-year growth in its high-margin services segment.',
        source: 'Bloomberg',
        imageUrl: 'https://images.unsplash.com/photo-1611532736597-de2d4265fba3?w=800',
        publishedAt: DateTime.now().subtract(const Duration(hours: 3)),
        relatedSymbols: ['AAPL'],
        sentiment: 'positive',
      ),
      NewsArticle(
        id: 'n3',
        title: 'Tesla Misses Delivery Estimates for Third Consecutive Quarter',
        summary: 'Tesla delivered 435,059 vehicles in Q3, falling short of analyst estimates of 470,000 units. The company cited production challenges and softening EV demand in key markets.',
        source: 'Reuters',
        imageUrl: 'https://images.unsplash.com/photo-1560958089-b8a1929cea89?w=800',
        publishedAt: DateTime.now().subtract(const Duration(hours: 6)),
        relatedSymbols: ['TSLA'],
        sentiment: 'negative',
      ),
      NewsArticle(
        id: 'n4',
        title: 'NVIDIA Announces New AI Chip Architecture, Stock Hits All-Time High',
        summary: 'NVIDIA unveiled its next-generation Blackwell Ultra architecture at GTC 2025, promising 4x performance improvements for large language model training.',
        source: 'The Verge',
        imageUrl: 'https://images.unsplash.com/photo-1591405351990-4726e331f141?w=800',
        publishedAt: DateTime.now().subtract(const Duration(hours: 8)),
        relatedSymbols: ['NVDA'],
        sentiment: 'positive',
      ),
      NewsArticle(
        id: 'n5',
        title: 'EUR/USD Edges Higher on Softer US Jobs Data',
        summary: 'The euro gained against the dollar after US non-farm payrolls came in below expectations, raising hopes for Federal Reserve rate cuts later this year.',
        source: 'FX Street',
        imageUrl: 'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?w=800',
        publishedAt: DateTime.now().subtract(const Duration(hours: 12)),
        relatedSymbols: ['EUR/USD'],
        sentiment: 'neutral',
      ),
      NewsArticle(
        id: 'n6',
        title: 'Solana DeFi Volume Reaches \$8B Weekly, Ecosystem Grows',
        summary: 'Solana-based decentralized exchanges processed over \$8 billion in weekly volume, surpassing Ethereum for the first time as developers flock to its low-fee ecosystem.',
        source: 'Decrypt',
        imageUrl: 'https://images.unsplash.com/photo-1639762681485-074b7f938ba0?w=800',
        publishedAt: DateTime.now().subtract(const Duration(hours: 15)),
        relatedSymbols: ['SOL', 'ETH'],
        sentiment: 'positive',
      ),
    ];
  }

  // ─── Mock User ──────────────────────────────────────────────────────────────
  static User getUser() {
    return const User(
      id: 'u1',
      name: 'Arjun Kumar',
      email: 'arjun@tradepro.com',
      balance: 24583.75,
      avatarUrl: 'https://i.pravatar.cc/150?img=68',
      accountType: 'Pro Trader',
    );
  }

  // ─── Chart Data ─────────────────────────────────────────────────────────────
  static List<double> getChartData(String assetId, String period) {
    final asset = getAssets().firstWhere((a) => a.id == assetId);
    int points;
    switch (period) {
      case '1H': points = 60; break;
      case '1D': points = 48; break;
      case '1W': points = 56; break;
      case '1M': points = 30; break;
      case '3M': points = 90; break;
      case '1Y': points = 52; break;
      default: points = 48;
    }
    return _generateChartData(asset.price, points, asset.isPositive);
  }

  static List<double> _generateSparkline(double basePrice, bool trending) {
    return _generateChartData(basePrice, 20, trending);
  }

  static List<double> _generateChartData(double basePrice, int points, bool trending) {
    final data = <double>[];
    double current = basePrice * (trending ? 0.95 : 1.05);
    for (int i = 0; i < points; i++) {
      final noise = (_random.nextDouble() - 0.48) * basePrice * 0.015;
      final trend = trending ? (basePrice * 0.001 * i / points) : -(basePrice * 0.001 * i / points);
      current = current + noise + trend;
      data.add(max(0, current));
    }
    return data;
  }
}
