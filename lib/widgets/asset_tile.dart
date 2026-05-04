import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import 'sparkline_widget.dart';

class AssetTile extends StatelessWidget {
  final Asset asset;
  final VoidCallback onTap;

  const AssetTile({super.key, required this.asset, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isPos = asset.isPositive;
    final color = isPos ? AppTheme.accentGreen : AppTheme.accentRed;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Row(children: [
          // Icon
          _AssetIcon(asset: asset),
          const SizedBox(width: 12),
          // Name & type
          Expanded(flex: 2, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(asset.symbol, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 2),
            Text(asset.name, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
          ])),
          // Sparkline
          Expanded(flex: 2, child: SparklineWidget(data: asset.sparklineData, isPositive: isPos, height: 40)),
          // Price
          Expanded(flex: 2, child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(_formatPrice(asset), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
              child: Text(
                '${isPos ? '+' : ''}${asset.changePercent.toStringAsFixed(2)}%',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
              ),
            ),
          ])),
        ]),
      ),
    );
  }

  String _formatPrice(Asset asset) {
    if (asset.type == 'forex') return asset.price.toStringAsFixed(4);
    if (asset.price >= 1000) return '\$${NumberFormat('#,##0.##').format(asset.price)}';
    return '\$${asset.price.toStringAsFixed(2)}';
  }
}

class _AssetIcon extends StatelessWidget {
  final Asset asset;
  const _AssetIcon({required this.asset});

  @override
  Widget build(BuildContext context) {
    final typeColors = {
      'crypto': AppTheme.accentOrange,
      'stock': AppTheme.accentBlue,
      'forex': AppTheme.accentGreen,
    };
    final color = typeColors[asset.type] ?? AppTheme.accentBlue;

    return Container(
      width: 44, height: 44,
      decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
      child: Center(
        child: asset.iconUrl.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(asset.iconUrl, width: 28, height: 28, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _FallbackIcon(symbol: asset.symbol, color: color)),
              )
            : _FallbackIcon(symbol: asset.symbol, color: color),
      ),
    );
  }
}

class _FallbackIcon extends StatelessWidget {
  final String symbol;
  final Color color;
  const _FallbackIcon({required this.symbol, required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      symbol.substring(0, symbol.length >= 2 ? 2 : 1),
      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color),
    );
  }
}
