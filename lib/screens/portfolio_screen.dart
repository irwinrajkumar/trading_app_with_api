import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/trading_notifier.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';

class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tradingProvider);
    if (state.isLoading) {
      return const Scaffold(
        backgroundColor: AppTheme.primaryBg,
        body: Center(
            child: CircularProgressIndicator(color: AppTheme.accentBlue)),
      );
    }
    final fmt = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final isPos = state.isPortfolioPositive;

    return Scaffold(
      backgroundColor: AppTheme.primaryBg,
      appBar: AppBar(
        title: const Text('Portfolio'),
        actions: [
          IconButton(icon: const Icon(Icons.tune_rounded), onPressed: () {})
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Portfolio Value Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A2A5E), Color(0xFF0F1B3D)]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.accentBlue.withOpacity(0.3)),
            ),
            child: Column(children: [
              const Text('Total Portfolio Value',
                  style:
                      TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
              const SizedBox(height: 8),
              Text(fmt.format(state.totalPortfolioValue),
                  style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -1)),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(isPos ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 16,
                    color: isPos ? AppTheme.accentGreen : AppTheme.accentRed),
                Text(
                  '${isPos ? '+' : ''}${fmt.format(state.totalPnL)} (${state.totalPnLPercent.toStringAsFixed(2)}%)',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isPos ? AppTheme.accentGreen : AppTheme.accentRed),
                ),
              ]),
              const SizedBox(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                _PortfolioStat(
                    label: 'Invested', value: fmt.format(state.totalInvested)),
                Container(
                    width: 1, height: 32, color: Colors.white.withOpacity(0.1)),
                _PortfolioStat(
                    label: "Today's P&L", value: '+\$412.30', isPositive: true),
              ]),
            ]),
          ),
          const SizedBox(height: 24),

          // Allocation pie chart
          const Text('Allocation',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 16),
          _AllocationChart(portfolio: state.portfolio),
          const SizedBox(height: 24),

          // Holdings
          const Text('Holdings',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 12),
          ...state.portfolio.map((pos) => _PositionCard(position: pos)),
          const SizedBox(height: 24),

          // Recent Orders
          const Text('Recent Orders',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 12),
          ...state.orders.take(5).map((o) => _OrderCard(order: o)),
        ]),
      ),
    );
  }
}

class _PortfolioStat extends StatelessWidget {
  final String label, value;
  final bool? isPositive;
  const _PortfolioStat(
      {required this.label, required this.value, this.isPositive});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(label,
          style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
      const SizedBox(height: 4),
      Text(value,
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isPositive == null
                  ? Colors.white
                  : isPositive!
                      ? AppTheme.accentGreen
                      : AppTheme.accentRed)),
    ]);
  }
}

class _AllocationChart extends StatefulWidget {
  final List<Position> portfolio;
  const _AllocationChart({required this.portfolio});
  @override
  State<_AllocationChart> createState() => _AllocationChartState();
}

class _AllocationChartState extends State<_AllocationChart> {
  int _touched = -1;

  @override
  Widget build(BuildContext context) {
    final total = widget.portfolio.fold(0.0, (s, p) => s + p.currentValue);
    final colors = [
      AppTheme.accentBlue,
      AppTheme.accentGreen,
      AppTheme.accentOrange,
      AppTheme.accentRed,
      const Color(0xFF8B5CF6)
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderColor)),
      child: Row(children: [
        SizedBox(
          width: 140,
          height: 140,
          child: PieChart(PieChartData(
            pieTouchData: PieTouchData(touchCallback: (ev, resp) {
              setState(() =>
                  _touched = resp?.touchedSection?.touchedSectionIndex ?? -1);
            }),
            sections: widget.portfolio.asMap().entries.map((e) {
              final pct = (e.value.currentValue / total) * 100;
              final isTouch = e.key == _touched;
              return PieChartSectionData(
                value: pct,
                color: colors[e.key % colors.length],
                radius: isTouch ? 58 : 50,
                title: isTouch ? '${pct.toStringAsFixed(1)}%' : '',
                titleStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white),
              );
            }).toList(),
            centerSpaceRadius: 30,
            sectionsSpace: 2,
          )),
        ),
        const SizedBox(width: 16),
        Expanded(
            child: Column(
          children: widget.portfolio.asMap().entries.map((e) {
            final pct = (e.value.currentValue / total) * 100;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                        color: colors[e.key % colors.length],
                        borderRadius: BorderRadius.circular(3))),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(e.value.asset.symbol,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600))),
                Text('${pct.toStringAsFixed(1)}%',
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 12)),
              ]),
            );
          }).toList(),
        )),
      ]),
    );
  }
}

class _PositionCard extends StatelessWidget {
  final Position position;
  const _PositionCard({required this.position});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(symbol: '\$');
    final isProfit = position.isProfit;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderColor)),
      child: Column(children: [
        Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(position.asset.symbol,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
                Text('${position.quantity.toStringAsFixed(4)} units',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary)),
              ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(fmt.format(position.currentValue),
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
            Row(children: [
              Icon(isProfit ? Icons.trending_up : Icons.trending_down,
                  size: 14,
                  color: isProfit ? AppTheme.accentGreen : AppTheme.accentRed),
              Text(
                '${isProfit ? '+' : ''}${fmt.format(position.profitLoss)} (${position.profitLossPercent.toStringAsFixed(2)}%)',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color:
                        isProfit ? AppTheme.accentGreen : AppTheme.accentRed),
              ),
            ]),
          ]),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          _PositionStat(
              label: 'Avg Buy',
              value: '\$${position.avgBuyPrice.toStringAsFixed(2)}'),
          const Spacer(),
          _PositionStat(
              label: 'Curr Price',
              value: '\$${position.asset.price.toStringAsFixed(2)}'),
          const Spacer(),
          _PositionStat(
              label: 'Invested', value: fmt.format(position.investedValue)),
        ]),
      ]),
    );
  }
}

class _PositionStat extends StatelessWidget {
  final String label, value;
  const _PositionStat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
      Text(value,
          style: const TextStyle(
              color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
    ]);
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final isBuy = order.type == 'buy';
    final statusColors = {
      'filled': AppTheme.accentGreen,
      'pending': AppTheme.accentOrange,
      'cancelled': AppTheme.accentRed
    };
    final statusColor = statusColors[order.status] ?? Colors.grey;
    final timeAgo = _timeAgo(order.timestamp);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderColor)),
      child: Row(children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
              color: (isBuy ? AppTheme.accentGreen : AppTheme.accentRed)
                  .withOpacity(0.15),
              borderRadius: BorderRadius.circular(10)),
          child: Icon(isBuy ? Icons.add_rounded : Icons.remove_rounded,
              color: isBuy ? AppTheme.accentGreen : AppTheme.accentRed,
              size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${isBuy ? 'Buy' : 'Sell'} ${order.asset.symbol}',
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          Text('${order.orderType.toUpperCase()} · $timeAgo',
              style:
                  const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('\$${order.total.toStringAsFixed(2)}',
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
                color: statusColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(5)),
            child: Text(order.status.toUpperCase(),
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: statusColor)),
          ),
        ]),
      ]),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
