import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/trading_notifier.dart';
import '../theme/app_theme.dart';
import '../widgets/asset_tile.dart';
import 'asset_detail_screen.dart';

class MarketsScreen extends ConsumerStatefulWidget {
  const MarketsScreen({super.key});
  @override
  ConsumerState<MarketsScreen> createState() => _MarketsScreenState();
}

class _MarketsScreenState extends ConsumerState<MarketsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _sortBy = 'price';
  String _search = '';
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    _tabCtrl.addListener(() {
      final tabs = ['all', 'crypto', 'stocks', 'forex'];
      ref.read(tradingProvider.notifier).setTab(tabs[_tabCtrl.index]);
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tradingProvider);
    var assets = state.filteredAssets;

    // Search filter
    if (_search.isNotEmpty) {
      assets = assets
          .where((a) =>
              a.symbol.toLowerCase().contains(_search.toLowerCase()) ||
              a.name.toLowerCase().contains(_search.toLowerCase()))
          .toList();
    }

    // Sort
    switch (_sortBy) {
      case 'change':
        assets.sort((a, b) => b.changePercent.compareTo(a.changePercent));
        break;
      case 'volume':
        assets.sort((a, b) => b.volume.compareTo(a.volume));
        break;
      default:
        assets.sort((a, b) => b.price.compareTo(a.price));
    }

    return Scaffold(
      backgroundColor: AppTheme.primaryBg,
      appBar: AppBar(
        title: const Text('Markets'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: TabBar(
            controller: _tabCtrl,
            indicatorColor: AppTheme.accentBlue,
            indicatorSize: TabBarIndicatorSize.label,
            labelColor: AppTheme.accentBlue,
            unselectedLabelColor: AppTheme.textMuted,
            labelStyle:
                const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            tabs: const [
              Tab(text: 'All'),
              Tab(text: 'Crypto'),
              Tab(text: 'Stocks'),
              Tab(text: 'Forex')
            ],
          ),
        ),
      ),
      body: Column(children: [
        // Search + Sort
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(children: [
            Expanded(
                child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _search = v),
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search assets...',
                prefixIcon: const Icon(Icons.search,
                    size: 20, color: AppTheme.textMuted),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                suffixIcon: _search.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear,
                            size: 18, color: AppTheme.textMuted),
                        onPressed: () {
                          setState(() {
                            _search = '';
                            _searchCtrl.clear();
                          });
                        })
                    : null,
              ),
            )),
            const SizedBox(width: 10),
            _SortButton(
                sortBy: _sortBy, onChanged: (v) => setState(() => _sortBy = v)),
          ]),
        ),
        // Market summary bar
        _MarketSummaryBar(state: state),
        const SizedBox(height: 8),
        // Asset list
        Expanded(
          child: assets.isEmpty
              ? const Center(
                  child: Text('No assets found',
                      style: TextStyle(color: AppTheme.textSecondary)))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: assets.length,
                  itemBuilder: (_, i) => AssetTile(
                    asset: assets[i],
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                AssetDetailScreen(asset: assets[i]))),
                  ),
                ),
        ),
      ]),
    );
  }
}

class _SortButton extends StatelessWidget {
  final String sortBy;
  final Function(String) onChanged;
  const _SortButton({required this.sortBy, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      color: AppTheme.cardBg,
      onSelected: onChanged,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderColor)),
        child: const Icon(Icons.sort_rounded, color: Colors.white, size: 22),
      ),
      itemBuilder: (_) => [
        _sortItem('price', 'Sort by Price'),
        _sortItem('change', 'Sort by Change'),
        _sortItem('volume', 'Sort by Volume'),
      ],
    );
  }

  PopupMenuItem<String> _sortItem(String value, String label) {
    return PopupMenuItem<String>(
      value: value,
      child: Text(label,
          style: TextStyle(
              color: sortBy == value ? AppTheme.accentBlue : Colors.white,
              fontWeight: sortBy == value ? FontWeight.w700 : FontWeight.w400)),
    );
  }
}

class _MarketSummaryBar extends StatelessWidget {
  final TradingState state;
  const _MarketSummaryBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final gainers = state.assets.where((a) => a.isPositive).length;
    final losers = state.assets.length - gainers;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderColor)),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        _SummaryItem(
            label: 'Gainers',
            value: gainers.toString(),
            color: AppTheme.accentGreen),
        Container(width: 1, height: 24, color: AppTheme.borderColor),
        _SummaryItem(
            label: 'Losers',
            value: losers.toString(),
            color: AppTheme.accentRed),
        Container(width: 1, height: 24, color: AppTheme.borderColor),
        _SummaryItem(
            label: 'Assets',
            value: state.assets.length.toString(),
            color: AppTheme.accentBlue),
      ]),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label, value;
  final Color color;
  const _SummaryItem(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text('$value $label',
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    ]);
  }
}
