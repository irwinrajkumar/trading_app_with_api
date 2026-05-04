import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/trading_notifier.dart';
import '../services/forex_service.dart';
import '../theme/app_theme.dart';

class ConverterScreen extends ConsumerStatefulWidget {
  const ConverterScreen({super.key});
  @override
  ConsumerState<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends ConsumerState<ConverterScreen> {
  final _amountCtrl = TextEditingController(text: '100');
  String _from = 'USD';
  String _to = 'EUR';
  ConversionResult? _result;
  bool _loading = false;
  String? _error;

  static const _currencies = [
    'USD',
    'EUR',
    'GBP',
    'JPY',
    'AUD',
    'CAD',
    'CHF',
    'INR',
    'SGD',
    'CNY',
    'BRL',
    'MXN',
    'NZD',
  ];

  static const _flags = {
    'USD': '🇺🇸',
    'EUR': '🇪🇺',
    'GBP': '🇬🇧',
    'JPY': '🇯🇵',
    'AUD': '🇦🇺',
    'CAD': '🇨🇦',
    'CHF': '🇨🇭',
    'INR': '🇮🇳',
    'SGD': '🇸🇬',
    'CNY': '🇨🇳',
    'BRL': '🇧🇷',
    'MXN': '🇲🇽',
    'NZD': '🇳🇿',
  };

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _convert() async {
    final amount = double.tryParse(_amountCtrl.text);
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Please enter a valid amount');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await ref.read(tradingProvider.notifier).convertCurrency(
          from: _from,
          to: _to,
          amount: amount,
        );
    setState(() {
      _result = result;
      _loading = false;
      _error = result == null ? 'Conversion failed. Please try again.' : null;
    });
  }

  void _swap() => setState(() {
        final tmp = _from;
        _from = _to;
        _to = tmp;
        _result = null;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBg,
      appBar: AppBar(title: const Text('Currency Converter')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A2A5E), Color(0xFF0F1B3D)]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.accentBlue.withOpacity(0.3)),
            ),
            child: Row(children: [
              const Icon(Icons.currency_exchange_rounded,
                  color: AppTheme.accentBlue, size: 32),
              const SizedBox(width: 14),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Live Exchange Rates',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
                Text('Powered by ExchangeRate-API',
                    style: TextStyle(
                        fontSize: 12, color: Colors.white.withOpacity(0.5))),
              ]),
            ]),
          ),
          const SizedBox(height: 24),

          // Amount input
          _buildLabel('Amount'),
          const SizedBox(height: 8),
          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
            ],
            style: const TextStyle(
                color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
            onChanged: (_) => setState(() => _result = null),
            decoration: const InputDecoration(
                hintText: '0.00',
                prefixIcon: Icon(Icons.attach_money_rounded,
                    color: AppTheme.textSecondary)),
          ),
          const SizedBox(height: 20),

          // From / Swap / To
          Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  _buildLabel('From'),
                  const SizedBox(height: 8),
                  _CurrencyDropdown(
                      value: _from,
                      currencies: _currencies,
                      flags: _flags,
                      onChanged: (v) => setState(() {
                            _from = v!;
                            _result = null;
                          })),
                ])),
            Padding(
              padding: const EdgeInsets.only(top: 22),
              child: GestureDetector(
                onTap: _swap,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: AppTheme.accentBlue.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppTheme.accentBlue.withOpacity(0.4))),
                  child: const Icon(Icons.swap_horiz_rounded,
                      color: AppTheme.accentBlue),
                ),
              ),
            ),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  _buildLabel('To'),
                  const SizedBox(height: 8),
                  _CurrencyDropdown(
                      value: _to,
                      currencies: _currencies,
                      flags: _flags,
                      onChanged: (v) => setState(() {
                            _to = v!;
                            _result = null;
                          })),
                ])),
          ]),
          const SizedBox(height: 24),

          // Convert button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _loading ? null : _convert,
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentBlue,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14))),
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5))
                  : const Text('Convert',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),

          if (_error != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: AppTheme.accentRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border:
                      Border.all(color: AppTheme.accentRed.withOpacity(0.3))),
              child: Row(children: [
                const Icon(Icons.error_outline,
                    color: AppTheme.accentRed, size: 18),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(_error!,
                        style: const TextStyle(
                            color: AppTheme.accentRed, fontSize: 13)))
              ]),
            ),
          ],

          if (_result != null) ...[
            const SizedBox(height: 24),
            _ResultCard(
                result: _result!,
                fromFlag: _flags[_from] ?? '',
                toFlag: _flags[_to] ?? ''),
          ],

          const SizedBox(height: 24),
          // Popular pairs
          _PopularPairs(
              onSelect: (f, t) => setState(() {
                    _from = f;
                    _to = t;
                    _result = null;
                  })),
        ]),
      ),
    );
  }

  Widget _buildLabel(String t) => Text(t,
      style: const TextStyle(
          color: AppTheme.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w500));
}

class _CurrencyDropdown extends StatelessWidget {
  final String value;
  final List<String> currencies;
  final Map<String, String> flags;
  final ValueChanged<String?> onChanged;
  const _CurrencyDropdown(
      {required this.value,
      required this.currencies,
      required this.flags,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderColor)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          dropdownColor: AppTheme.cardBg,
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: AppTheme.textSecondary),
          items: currencies
              .map((c) => DropdownMenuItem(
                    value: c,
                    child: Row(children: [
                      Text(flags[c] ?? '🏳'),
                      const SizedBox(width: 6),
                      Text(c)
                    ]),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final ConversionResult result;
  final String fromFlag, toFlag;
  const _ResultCard(
      {required this.result, required this.fromFlag, required this.toFlag});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.accentGreen.withOpacity(0.4)),
      ),
      child: Column(children: [
        Text('${result.amount.toStringAsFixed(2)} $fromFlag ${result.from}',
            style:
                const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
        const SizedBox(height: 4),
        const Icon(Icons.arrow_downward_rounded,
            color: AppTheme.accentGreen, size: 20),
        const SizedBox(height: 4),
        Text(
          '${_fmt(result.converted)} $toFlag ${result.to}',
          style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: AppTheme.accentGreen),
        ),
        const SizedBox(height: 16),
        Divider(color: AppTheme.borderColor),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _RateItem(
              label: '1 ${result.from} =',
              value: '${_fmt6(result.rate)} ${result.to}'),
          Container(width: 1, height: 30, color: AppTheme.borderColor),
          _RateItem(
              label: '1 ${result.to} =',
              value: '${_fmt6(result.inverse)} ${result.from}'),
        ]),
      ]),
    );
  }

  String _fmt(double v) =>
      v >= 1000 ? v.toStringAsFixed(2) : v.toStringAsFixed(4);
  String _fmt6(double v) => v.toStringAsFixed(v >= 100 ? 2 : 4);
}

class _RateItem extends StatelessWidget {
  final String label, value;
  const _RateItem({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(label,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
        const SizedBox(height: 3),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700)),
      ]);
}

class _PopularPairs extends StatelessWidget {
  final Function(String, String) onSelect;
  const _PopularPairs({required this.onSelect});

  @override
  Widget build(BuildContext context) {
    const pairs = [
      {'from': 'USD', 'to': 'INR', 'label': 'USD → INR'},
      {'from': 'USD', 'to': 'EUR', 'label': 'USD → EUR'},
      {'from': 'EUR', 'to': 'GBP', 'label': 'EUR → GBP'},
      {'from': 'USD', 'to': 'JPY', 'label': 'USD → JPY'},
      {'from': 'GBP', 'to': 'USD', 'label': 'GBP → USD'},
      {'from': 'USD', 'to': 'AUD', 'label': 'USD → AUD'},
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Popular Pairs',
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
      const SizedBox(height: 12),
      Wrap(
          spacing: 10,
          runSpacing: 10,
          children: pairs
              .map((p) => GestureDetector(
                    onTap: () => onSelect(p['from']!, p['to']!),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                          color: AppTheme.cardBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.borderColor)),
                      child: Text(p['label']!,
                          style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                    ),
                  ))
              .toList()),
    ]);
  }
}
