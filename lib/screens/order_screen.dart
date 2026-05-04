import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../providers/trading_notifier.dart';
import '../theme/app_theme.dart';

class OrderScreen extends ConsumerStatefulWidget {
  final Asset asset;
  final String type; // buy or sell
  const OrderScreen({super.key, required this.asset, required this.type});
  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _qtyCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  String _orderType = 'market';
  double _sliderValue = 25;

  bool get isBuy => widget.type == 'buy';
  Color get actionColor => isBuy ? AppTheme.accentGreen : AppTheme.accentRed;
  double get qty => double.tryParse(_qtyCtrl.text) ?? 0;
  double get limitPrice =>
      double.tryParse(_priceCtrl.text) ?? widget.asset.price;
  double get total =>
      qty * (_orderType == 'market' ? widget.asset.price : limitPrice);

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _tabCtrl.addListener(() {
      final types = ['market', 'limit', 'stop'];
      setState(() => _orderType = types[_tabCtrl.index]);
    });
    _priceCtrl.text = widget.asset.price.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _placeOrder() {
    if (qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enter a valid quantity'),
            backgroundColor: AppTheme.accentRed),
      );
      return;
    }
    ref.read(tradingProvider.notifier).placeOrder(
          asset: widget.asset,
          type: widget.type,
          orderType: _orderType,
          quantity: qty,
          price: limitPrice,
        );
    _showSuccessDialog();
  }

  void _showSuccessDialog() {
    showDialog(
        context: context,
        builder: (_) => Dialog(
              backgroundColor: AppTheme.cardBg,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                        color: actionColor.withOpacity(0.15),
                        shape: BoxShape.circle),
                    child:
                        Icon(Icons.check_rounded, color: actionColor, size: 32),
                  ),
                  const SizedBox(height: 16),
                  const Text('Order Placed!',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                  const SizedBox(height: 8),
                  Text(
                    '${isBuy ? 'Buy' : 'Sell'} ${qty.toStringAsFixed(4)} ${widget.asset.symbol}\n@\$${limitPrice.toStringAsFixed(2)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: actionColor,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12))),
                        child: const Text('Done',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                      )),
                ]),
              ),
            ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBg,
      appBar: AppBar(
        title: Text('${isBuy ? 'Buy' : 'Sell'} ${widget.asset.symbol}'),
        leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // Price display
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderColor)),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Market Price',
                            style: TextStyle(
                                color: AppTheme.textSecondary, fontSize: 12)),
                        Text('\$${widget.asset.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white)),
                      ]),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                        color: (widget.asset.isPositive
                                ? AppTheme.accentGreen
                                : AppTheme.accentRed)
                            .withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(
                      '${widget.asset.isPositive ? '+' : ''}${widget.asset.changePercent.toStringAsFixed(2)}%',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: widget.asset.isPositive
                              ? AppTheme.accentGreen
                              : AppTheme.accentRed),
                    ),
                  ),
                ]),
          ),
          const SizedBox(height: 16),

          // Order Type tabs
          Container(
            decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderColor)),
            child: TabBar(
              controller: _tabCtrl,
              indicator: BoxDecoration(
                  color: actionColor, borderRadius: BorderRadius.circular(10)),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: AppTheme.textMuted,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              tabs: const [
                Tab(text: 'Market'),
                Tab(text: 'Limit'),
                Tab(text: 'Stop')
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quantity input
          _buildLabel('Quantity'),
          const SizedBox(height: 8),
          TextField(
            controller: _qtyCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
            ],
            style: const TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: '0.00',
              suffixText: widget.asset.symbol,
              suffixStyle: const TextStyle(
                  color: AppTheme.textSecondary, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 12),

          // % Buttons
          Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ['25%', '50%', '75%', '100%'].map((p) {
                final pct = int.parse(p.replaceAll('%', ''));
                return GestureDetector(
                  onTap: () => setState(() => _sliderValue = pct.toDouble()),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: _sliderValue == pct
                          ? actionColor.withOpacity(0.2)
                          : AppTheme.cardBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: _sliderValue == pct
                              ? actionColor
                              : AppTheme.borderColor),
                    ),
                    child: Text(p,
                        style: TextStyle(
                            color: _sliderValue == pct
                                ? actionColor
                                : AppTheme.textMuted,
                            fontWeight: FontWeight.w700,
                            fontSize: 13)),
                  ),
                );
              }).toList()),
          const SizedBox(height: 16),

          // Limit price (if not market)
          if (_orderType != 'market') ...[
            _buildLabel(_orderType == 'limit' ? 'Limit Price' : 'Stop Price'),
            const SizedBox(height: 8),
            TextField(
              controller: _priceCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
              ],
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700),
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                  hintText: '0.00',
                  prefixText: '\$',
                  prefixStyle: TextStyle(color: AppTheme.textSecondary)),
            ),
            const SizedBox(height: 16),
          ],

          // Order Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderColor)),
            child: Column(children: [
              _summaryRow('Order Type', _orderType.toUpperCase()),
              const SizedBox(height: 10),
              _summaryRow('Quantity',
                  '${qty.toStringAsFixed(4)} ${widget.asset.symbol}'),
              const SizedBox(height: 10),
              _summaryRow('Price',
                  '\$${(_orderType == 'market' ? widget.asset.price : limitPrice).toStringAsFixed(2)}'),
              const SizedBox(height: 10),
              Divider(color: AppTheme.borderColor),
              const SizedBox(height: 10),
              _summaryRow('Total', '\$${total.toStringAsFixed(2)}',
                  highlight: true),
            ]),
          ),
          const SizedBox(height: 24),

          // Submit button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _placeOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: actionColor,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(
                '${isBuy ? 'Buy' : 'Sell'} ${widget.asset.symbol}',
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
              'Orders may take a few seconds to process. Market orders execute at current market price.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(text,
      style: const TextStyle(
          color: AppTheme.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w500));

  Widget _summaryRow(String label, String value, {bool highlight = false}) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
      Text(value,
          style: TextStyle(
              color: highlight ? actionColor : Colors.white,
              fontSize: 13,
              fontWeight: highlight ? FontWeight.w800 : FontWeight.w600)),
    ]);
  }
}
