import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/trading_notifier.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/asset_tile.dart';
import '../widgets/sparkline_widget.dart';
import 'asset_detail_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tradingProvider);
    if (state.isLoading) return const _LoadingScreen();
    final user = state.user!;

    return Scaffold(
      backgroundColor: AppTheme.primaryBg,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 0,
            floating: true,
            backgroundColor: AppTheme.primaryBg,
            title: Row(children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage(user.avatarUrl),
              ),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Good morning,',
                    style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                Text(user.name.split(' ')[0],
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
              ]),
            ]),
            actions: [
              IconButton(
                  icon: const Icon(Icons.notifications_outlined,
                      color: Colors.white),
                  onPressed: () {}),
              IconButton(
                  icon: const Icon(Icons.search, color: Colors.white),
                  onPressed: () {}),
            ],
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Balance Card
                    _BalanceCard(user: user, state: state),
                    const SizedBox(height: 24),

                    // Quick Actions
                    const _QuickActions(),
                    const SizedBox(height: 24),

                    // Top Movers
                    _SectionHeader(title: 'Top Movers', onSeeAll: () {}),
                    const SizedBox(height: 12),
                    _TopMovers(assets: state.assets),
                    const SizedBox(height: 24),

                    // Market Overview
                    _SectionHeader(title: 'Markets', onSeeAll: () {}),
                    const SizedBox(height: 12),
                  ]),
            ),
          ),

          // Asset list
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => AssetTile(
                  asset: state.assets[i],
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AssetDetailScreen(asset: state.assets[i]),
                      )),
                ),
                childCount: state.assets.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final User user;
  final TradingState state;
  const _BalanceCard({required this.user, required this.state});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final pnl = state.totalPnL;
    final isPos = state.isPortfolioPositive;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2A5E), Color(0xFF0F1B3D)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.accentBlue.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
              color: AppTheme.accentBlue.withOpacity(0.1),
              blurRadius: 20,
              spreadRadius: 2)
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('Available Balance',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.6), fontSize: 13)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.accentBlue.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(user.accountType,
                style: const TextStyle(
                    color: AppTheme.accentBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ),
        ]),
        const SizedBox(height: 8),
        Text(fmt.format(user.balance),
            style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -1)),
        const SizedBox(height: 16),
        Divider(color: Colors.white.withOpacity(0.1)),
        const SizedBox(height: 12),
        Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Portfolio Value',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.5), fontSize: 12)),
            Text(fmt.format(state.totalPortfolioValue),
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ]),
          const Spacer(),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('Total P&L',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.5), fontSize: 12)),
            Row(children: [
              Icon(isPos ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 14,
                  color: isPos ? AppTheme.accentGreen : AppTheme.accentRed),
              Text(
                '${isPos ? '+' : ''}${fmt.format(pnl)} (${state.totalPnLPercent.toStringAsFixed(2)}%)',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isPos ? AppTheme.accentGreen : AppTheme.accentRed),
              ),
            ]),
          ]),
        ]),
      ]),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final actions = [
      {
        'icon': Icons.add_circle_rounded,
        'label': 'Deposit',
        'color': AppTheme.accentGreen
      },
      {
        'icon': Icons.remove_circle_rounded,
        'label': 'Withdraw',
        'color': AppTheme.accentRed
      },
      {
        'icon': Icons.swap_horiz_rounded,
        'label': 'Transfer',
        'color': AppTheme.accentBlue
      },
      {
        'icon': Icons.history_rounded,
        'label': 'History',
        'color': AppTheme.accentOrange
      },
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: actions
          .map((a) => _QuickActionBtn(
                icon: a['icon'] as IconData,
                label: a['label'] as String,
                color: a['color'] as Color,
              ))
          .toList(),
    );
  }
}

class _QuickActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _QuickActionBtn(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16)),
        child: Icon(icon, color: color, size: 26),
      ),
      const SizedBox(height: 6),
      Text(label,
          style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500)),
    ]);
  }
}

class _TopMovers extends StatelessWidget {
  final List<Asset> assets;
  const _TopMovers({required this.assets});

  @override
  Widget build(BuildContext context) {
    final sorted = [...assets]
      ..sort((a, b) => b.changePercent.abs().compareTo(a.changePercent.abs()));
    final top = sorted.take(5).toList();
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: top.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => _MoverCard(asset: top[i]),
      ),
    );
  }
}

class _MoverCard extends StatelessWidget {
  final Asset asset;
  const _MoverCard({required this.asset});

  @override
  Widget build(BuildContext context) {
    final isPos = asset.isPositive;
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => AssetDetailScreen(asset: asset))),
      child: Container(
        width: 130,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isPos
                  ? AppTheme.accentGreen.withOpacity(0.3)
                  : AppTheme.accentRed.withOpacity(0.3)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(asset.symbol,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: (isPos ? AppTheme.accentGreen : AppTheme.accentRed)
                    .withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${isPos ? '+' : ''}${asset.changePercent.toStringAsFixed(2)}%',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isPos ? AppTheme.accentGreen : AppTheme.accentRed),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          SparklineWidget(
              data: asset.sparklineData, isPositive: isPos, height: 32),
          const SizedBox(height: 6),
          Text(
            asset.type == 'forex'
                ? asset.price.toStringAsFixed(4)
                : '\$${_formatPrice(asset.price)}',
            style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ]),
      ),
    );
  }

  String _formatPrice(double price) {
    if (price >= 1000) return NumberFormat('#,##0.##').format(price);
    return price.toStringAsFixed(2);
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;
  const _SectionHeader({required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(title,
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
      TextButton(
          onPressed: onSeeAll,
          child: const Text('See all',
              style: TextStyle(
                  color: AppTheme.accentBlue,
                  fontSize: 13,
                  fontWeight: FontWeight.w600))),
    ]);
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppTheme.primaryBg,
      body:
          Center(child: CircularProgressIndicator(color: AppTheme.accentBlue)),
    );
  }
}
