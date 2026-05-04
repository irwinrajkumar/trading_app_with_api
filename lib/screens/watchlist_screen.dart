import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/trading_notifier.dart';
import '../theme/app_theme.dart';
import '../widgets/asset_tile.dart';
import 'asset_detail_screen.dart';

class WatchlistScreen extends ConsumerWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tradingProvider);
    final assets = state.watchlistAssets;

    return Scaffold(
      backgroundColor: AppTheme.primaryBg,
      appBar: AppBar(
        title: const Text('Watchlist'),
        actions: [
          IconButton(icon: const Icon(Icons.add_rounded), onPressed: () {})
        ],
      ),
      body: assets.isEmpty
          ? const _EmptyWatchlist()
          : Column(children: [
              // Summary stats
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(children: [
                  Text('${assets.length} assets tracked',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13)),
                  const Spacer(),
                  Text('${assets.where((a) => a.isPositive).length} gainers',
                      style: const TextStyle(
                          color: AppTheme.accentGreen,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                  const Text(' · ',
                      style: TextStyle(color: AppTheme.textMuted)),
                  Text('${assets.where((a) => !a.isPositive).length} losers',
                      style: const TextStyle(
                          color: AppTheme.accentRed,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ]),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: assets.length,
                  itemBuilder: (_, i) {
                    final asset = assets[i];
                    return Dismissible(
                      key: Key(asset.id),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => ref
                          .read(tradingProvider.notifier)
                          .toggleWatchlist(asset.id),
                      background: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                            color: AppTheme.accentRed.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16)),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete_outline,
                            color: AppTheme.accentRed),
                      ),
                      child: AssetTile(
                        asset: asset,
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    AssetDetailScreen(asset: asset))),
                      ),
                    );
                  },
                ),
              ),
            ]),
    );
  }
}

class _EmptyWatchlist extends StatelessWidget {
  const _EmptyWatchlist();

  @override
  Widget build(BuildContext context) {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
            color: AppTheme.cardBg, borderRadius: BorderRadius.circular(24)),
        child: const Icon(Icons.bookmark_border_rounded,
            size: 40, color: AppTheme.textMuted),
      ),
      const SizedBox(height: 16),
      const Text('No Assets in Watchlist',
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
      const SizedBox(height: 8),
      const Text('Add assets to track their prices',
          style: TextStyle(color: AppTheme.textSecondary)),
      const SizedBox(height: 24),
      ElevatedButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.add_rounded),
        label: const Text('Browse Markets'),
      ),
    ]));
  }
}
