import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/trading_notifier.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'markets_screen.dart';
import 'portfolio_screen.dart';
import 'watchlist_screen.dart';
import 'news_screen.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});
  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    MarketsScreen(),
    PortfolioScreen(),
    WatchlistScreen(),
    NewsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Initialize trading data once when MainScreen mounts
    Future.microtask(() => ref.read(tradingProvider.notifier).initialize());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.secondaryBg,
          border: const Border(
              top: BorderSide(color: AppTheme.borderColor, width: 1)),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                    icon: Icons.home_rounded,
                    label: 'Home',
                    index: 0,
                    currentIndex: _currentIndex,
                    onTap: _onTap),
                _NavItem(
                    icon: Icons.bar_chart_rounded,
                    label: 'Markets',
                    index: 1,
                    currentIndex: _currentIndex,
                    onTap: _onTap),
                _NavItem(
                    icon: Icons.pie_chart_rounded,
                    label: 'Portfolio',
                    index: 2,
                    currentIndex: _currentIndex,
                    onTap: _onTap),
                _NavItem(
                    icon: Icons.bookmark_rounded,
                    label: 'Watchlist',
                    index: 3,
                    currentIndex: _currentIndex,
                    onTap: _onTap),
                _NavItem(
                    icon: Icons.newspaper_rounded,
                    label: 'News',
                    index: 4,
                    currentIndex: _currentIndex,
                    onTap: _onTap),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onTap(int index) => setState(() => _currentIndex = index);
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index, currentIndex;
  final Function(int) onTap;

  const _NavItem(
      {required this.icon,
      required this.label,
      required this.index,
      required this.currentIndex,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isSelected = index == currentIndex;
    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.accentBlue.withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon,
              color: isSelected ? AppTheme.accentBlue : AppTheme.textMuted,
              size: 22),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  color:
                      isSelected ? AppTheme.accentBlue : AppTheme.textMuted)),
        ]),
      ),
    );
  }
}
