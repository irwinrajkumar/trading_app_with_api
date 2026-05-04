# 📈 TradePro — Multi-Asset Trading App (Flutter + Dart)

A full-featured, professional trading application built with Flutter & Dart.

---

## 🚀 Features

| Screen | Features |
|--------|----------|
| 🔐 Login | Email/password login, demo account, animated UI |
| 🏠 Home | Balance card, portfolio P&L, top movers, market overview |
| 📊 Markets | All / Crypto / Stocks / Forex tabs, search, sort, live prices |
| 📈 Asset Detail | Interactive chart (1H/1D/1W/1M/3M/1Y), order book, stats |
| 💼 Buy / Sell | Market / Limit / Stop orders, quantity slider, confirmation |
| 🗂 Portfolio | Holdings, allocation pie chart, P&L per position, order history |
| ⭐ Watchlist | Swipe-to-remove, live prices, add/remove with bookmark button |
| 📰 News | Featured article, sentiment tags, related symbols |

---

## 🏗 Project Structure

```
lib/
├── main.dart                    # App entry point
├── theme/
│   └── app_theme.dart           # Dark theme colors & styles
├── models/
│   └── models.dart              # Asset, Position, Order, News, User
├── services/
│   ├── mock_data.dart           # Realistic mock trading data
│   └── trading_provider.dart   # State management (Provider)
├── screens/
│   ├── login_screen.dart        # Auth / Login UI
│   ├── main_screen.dart         # Bottom nav container
│   ├── home_screen.dart         # Dashboard
│   ├── markets_screen.dart      # Market listing
│   ├── asset_detail_screen.dart # Chart + order book
│   ├── order_screen.dart        # Buy/Sell order placement
│   ├── portfolio_screen.dart    # Holdings + P&L
│   ├── watchlist_screen.dart    # Watchlist with swipe
│   └── news_screen.dart         # Market news feed
└── widgets/
    ├── asset_tile.dart          # Reusable asset list item
    └── sparkline_widget.dart    # Mini price chart widget
```

---

## 🛠 Setup & Run

### Prerequisites
- Flutter SDK ≥ 3.10.0
- Dart SDK ≥ 3.0.0
- Android Studio / VS Code

### Steps

```bash
# 1. Navigate to the project folder
cd multi_asset_trading

# 2. Get dependencies
flutter pub get

# 3. Run on a device/emulator
flutter run

# 4. Build APK (Android)
flutter build apk --release

# 5. Build IPA (iOS)
flutter build ios --release
```

---

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| `fl_chart` | Interactive price charts & pie charts |
| `provider` | State management |
| `intl` | Currency & number formatting |
| `http` | HTTP requests (for live API integration) |
| `shared_preferences` | Local storage |
| `cached_network_image` | Image caching |
| `shimmer` | Loading skeleton animations |
| `flutter_animate` | Smooth UI animations |

---

## 🎨 Design System

- **Background:** `#0A0E1A` (Deep Navy)
- **Card:** `#1A2235`
- **Buy Color:** `#10B981` (Emerald Green)
- **Sell Color:** `#EF4444` (Red)
- **Accent:** `#3B82F6` (Blue)
- **Typography:** Georgia (headings) + Calibri (body)

---

## 🔌 Connect to Real API

To plug in live data, replace `MockDataService` in `trading_provider.dart`:

```dart
// Replace mock calls with your API:
// Crypto: CoinGecko API (free)
// Stocks: Alpha Vantage / Polygon.io
// Forex: exchangerate-api.com / OANDA
// News: CryptoPanic / NewsAPI

final response = await http.get(Uri.parse('https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd'));
```

---

## 📱 Supported Platforms
- ✅ Android
- ✅ iOS
- ✅ Web (flutter build web)

---

Built with ❤️ using Flutter & Dart
