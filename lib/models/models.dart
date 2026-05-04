// ─── Asset Model ─────────────────────────────────────────────────────────────
class Asset {
  final String id;
  final String symbol;
  final String name;
  final String type; // stock, crypto, forex
  final double price;
  final double change;
  final double changePercent;
  final double high24h;
  final double low24h;
  final double volume;
  final double marketCap;
  final String iconUrl;
  final List<double> sparklineData;

  const Asset({
    required this.id,
    required this.symbol,
    required this.name,
    required this.type,
    required this.price,
    required this.change,
    required this.changePercent,
    required this.high24h,
    required this.low24h,
    required this.volume,
    required this.marketCap,
    required this.iconUrl,
    required this.sparklineData,
  });

  bool get isPositive => change >= 0;
}

// ─── Portfolio Position ───────────────────────────────────────────────────────
class Position {
  final Asset asset;
  final double quantity;
  final double avgBuyPrice;

  const Position({
    required this.asset,
    required this.quantity,
    required this.avgBuyPrice,
  });

  double get currentValue => asset.price * quantity;
  double get investedValue => avgBuyPrice * quantity;
  double get profitLoss => currentValue - investedValue;
  double get profitLossPercent => ((currentValue - investedValue) / investedValue) * 100;
  bool get isProfit => profitLoss >= 0;
}

// ─── Order Model ──────────────────────────────────────────────────────────────
class Order {
  final String id;
  final Asset asset;
  final String type; // buy, sell
  final String orderType; // market, limit, stop
  final double quantity;
  final double price;
  final String status; // pending, filled, cancelled
  final DateTime timestamp;

  const Order({
    required this.id,
    required this.asset,
    required this.type,
    required this.orderType,
    required this.quantity,
    required this.price,
    required this.status,
    required this.timestamp,
  });

  double get total => quantity * price;
}

// ─── News Model ───────────────────────────────────────────────────────────────
class NewsArticle {
  final String id;
  final String title;
  final String summary;
  final String source;
  final String imageUrl;
  final DateTime publishedAt;
  final List<String> relatedSymbols;
  final String sentiment; // positive, negative, neutral

  const NewsArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.source,
    required this.imageUrl,
    required this.publishedAt,
    required this.relatedSymbols,
    required this.sentiment,
  });
}

// ─── User Model ───────────────────────────────────────────────────────────────
class User {
  final String id;
  final String name;
  final String email;
  final double balance;
  final String avatarUrl;
  final String accountType;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.balance,
    required this.avatarUrl,
    required this.accountType,
  });
}
