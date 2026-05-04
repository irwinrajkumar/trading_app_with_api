import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../providers/trading_notifier.dart';
import '../theme/app_theme.dart';
import '../widgets/live_badge.dart';
import 'order_screen.dart';

class AssetDetailScreen extends ConsumerStatefulWidget {
  final Asset asset;
  const AssetDetailScreen({super.key, required this.asset});
  @override
  ConsumerState<AssetDetailScreen> createState() => _AssetDetailScreenState();
}

class _AssetDetailScreenState extends ConsumerState<AssetDetailScreen> {
  String _period = '1D';
  List<double> _chartData = [];
  bool _chartLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChart();
  }

  Future<void> _loadChart() async {
    setState(() => _chartLoading = true);
    final data = await ref.read(tradingProvider.notifier).fetchChartData(
          widget.asset.id,
          widget.asset.type,
          _period,
        );
    if (mounted) {
      setState(() {
        _chartData = data;
        _chartLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final asset = widget.asset;
    final isPos = asset.isPositive;
    final color = isPos ? AppTheme.accentGreen : AppTheme.accentRed;
    final state = ref.watch(tradingProvider);
    final inWatchlist = state.watchlistIds.contains(asset.id);

    return Scaffold(
      backgroundColor: AppTheme.primaryBg,
      appBar: AppBar(
        title: Row(children: [
          Text(asset.symbol),
          const SizedBox(width: 8),
          LiveBadge(isLive: state.isLive),
        ]),
        actions: [
          IconButton(
              icon: Icon(inWatchlist ? Icons.bookmark : Icons.bookmark_outline,
                  color: inWatchlist ? AppTheme.accentBlue : Colors.white),
              onPressed: () =>
                  ref.read(tradingProvider.notifier).toggleWatchlist(asset.id)),
          IconButton(icon: const Icon(Icons.share_outlined), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(children: [
            // Price
            Row(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(asset.name,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 13)),
                const SizedBox(height: 4),
                Text(_formatPrice(asset),
                    style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -1)),
                Row(children: [
                  Icon(isPos ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 16, color: color),
                  Text(
                      '${isPos ? '+' : ''}\$${asset.change.abs().toStringAsFixed(asset.type == 'forex' ? 4 : 2)} (${isPos ? '+' : ''}${asset.changePercent.toStringAsFixed(2)}%)',
                      style: TextStyle(
                          color: color,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                ]),
              ]),
              const Spacer(),
              _TypeBadge(type: asset.type),
            ]),
            const SizedBox(height: 24),

            // Chart
            _chartLoading
                ? Container(
                    height: 200,
                    decoration: BoxDecoration(
                        color: AppTheme.cardBg,
                        borderRadius: BorderRadius.circular(16)),
                    child: const Center(
                        child: CircularProgressIndicator(
                            color: AppTheme.accentBlue, strokeWidth: 2)))
                : _ChartSection(chartData: _chartData, isPositive: isPos),
            const SizedBox(height: 12),

            // Period selector
            _PeriodSelector(
                selected: _period,
                onSelect: (p) {
                  setState(() => _period = p);
                  _loadChart();
                }),
            const SizedBox(height: 24),

            // Stats
            _StatsGrid(asset: asset),
            const SizedBox(height: 24),

            // Order book
            _OrderBookPreview(asset: asset),
            const SizedBox(height: 100),
          ]),
        ),
      ),
      bottomSheet: _BuySellBar(asset: asset),
    );
  }

  String _formatPrice(Asset a) {
    if (a.type == 'forex') return a.price.toStringAsFixed(4);
    if (a.price >= 1000) return '\$${NumberFormat('#,##0.##').format(a.price)}';
    return '\$${a.price.toStringAsFixed(2)}';
  }
}

class _ChartSection extends StatelessWidget {
  final List<double> chartData;
  final bool isPositive;
  const _ChartSection({required this.chartData, required this.isPositive});

  @override
  Widget build(BuildContext context) {
    if (chartData.isEmpty) return const SizedBox(height: 200);
    final color = isPositive ? AppTheme.accentGreen : AppTheme.accentRed;
    final min = chartData.reduce((a, b) => a < b ? a : b);
    final max = chartData.reduce((a, b) => a > b ? a : b);
    final spots = chartData
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();

    return SizedBox(
        height: 200,
        child: LineChart(LineChartData(
          minY: min * 0.998,
          maxY: max * 1.002,
          gridData: FlGridData(
              show: true,
              horizontalInterval: (max - min) / 4,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: AppTheme.borderColor, strokeWidth: 0.5),
              drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(
                sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 60,
                    getTitlesWidget: (v, _) => Text(_fmt(v),
                        style: const TextStyle(
                            color: AppTheme.textMuted, fontSize: 10)))),
            bottomTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => AppTheme.cardBg,
                  getTooltipItems: (s) => s
                      .map((sp) => LineTooltipItem(
                          '\$${_fmt(sp.y)}',
                          const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13)))
                      .toList())),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.3,
              color: color,
              barWidth: 2.5,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        color.withOpacity(0.3),
                        color.withOpacity(0.0)
                      ])),
            )
          ],
        )));
  }

  String _fmt(double v) =>
      v >= 1000 ? NumberFormat('#,##0').format(v) : v.toStringAsFixed(2);
}

class _PeriodSelector extends StatelessWidget {
  final String selected;
  final Function(String) onSelect;
  const _PeriodSelector({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: ['1H', '1D', '1W', '1M', '3M', '1Y']
            .map((p) => GestureDetector(
                  onTap: () => onSelect(p),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                        color: selected == p
                            ? AppTheme.accentBlue
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(p,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: selected == p
                                ? Colors.white
                                : AppTheme.textMuted)),
                  ),
                ))
            .toList());
  }
}

class _StatsGrid extends StatelessWidget {
  final Asset asset;
  const _StatsGrid({required this.asset});
  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.compact(locale: 'en');
    final items = [
      {'label': '24h High', 'value': '\$${asset.high24h.toStringAsFixed(2)}'},
      {'label': '24h Low', 'value': '\$${asset.low24h.toStringAsFixed(2)}'},
      {'label': '24h Volume', 'value': '\$${fmt.format(asset.volume)}'},
      if (asset.marketCap > 0)
        {'label': 'Market Cap', 'value': '\$${fmt.format(asset.marketCap)}'},
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderColor)),
      child: Column(children: [
        const Row(children: [
          Text('Statistics',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white))
        ]),
        const SizedBox(height: 14),
        ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(item['label']!,
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13)),
                  Text(item['value']!,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ]))),
      ]),
    );
  }
}

class _OrderBookPreview extends StatelessWidget {
  final Asset asset;
  const _OrderBookPreview({required this.asset});
  @override
  Widget build(BuildContext context) {
    final bids =
        List.generate(4, (i) => asset.price - (i + 1) * asset.price * 0.002);
    final asks =
        List.generate(4, (i) => asset.price + (i + 1) * asset.price * 0.002);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderColor)),
      child: Column(children: [
        const Row(children: [
          Text('Order Book',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white))
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
              child: Column(children: [
            const Text('BID',
                style: TextStyle(
                    color: AppTheme.accentGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...bids.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(p.toStringAsFixed(2),
                          style: const TextStyle(
                              color: AppTheme.accentGreen,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                      Text(
                          '${(1.5 + bids.indexOf(p) * 0.3).toStringAsFixed(3)}',
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 12)),
                    ]))),
          ])),
          Container(
              width: 1,
              height: 80,
              color: AppTheme.borderColor,
              margin: const EdgeInsets.symmetric(horizontal: 12)),
          Expanded(
              child: Column(children: [
            const Text('ASK',
                style: TextStyle(
                    color: AppTheme.accentRed,
                    fontSize: 12,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...asks.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(p.toStringAsFixed(2),
                          style: const TextStyle(
                              color: AppTheme.accentRed,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                      Text(
                          '${(0.8 + asks.indexOf(p) * 0.2).toStringAsFixed(3)}',
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 12)),
                    ]))),
          ])),
        ]),
      ]),
    );
  }
}

class _BuySellBar extends StatelessWidget {
  final Asset asset;
  const _BuySellBar({required this.asset});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(
          color: AppTheme.secondaryBg,
          border: const Border(top: BorderSide(color: AppTheme.borderColor))),
      child: Row(children: [
        Expanded(
            child: ElevatedButton(
          onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => OrderScreen(asset: asset, type: 'buy'))),
          style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentGreen,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14))),
          child: const Text('BUY',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1)),
        )),
        const SizedBox(width: 12),
        Expanded(
            child: ElevatedButton(
          onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => OrderScreen(asset: asset, type: 'sell'))),
          style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentRed,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14))),
          child: const Text('SELL',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1)),
        )),
      ]),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  final String type;
  const _TypeBadge({required this.type});
  @override
  Widget build(BuildContext context) {
    final colors = {
      'crypto': AppTheme.accentOrange,
      'stock': AppTheme.accentBlue,
      'forex': AppTheme.accentGreen
    };
    final color = colors[type] ?? AppTheme.accentBlue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.4))),
      child: Text(type.toUpperCase(),
          style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1)),
    );
  }
}
