import 'package:flutter/material.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../common/forms.dart';
import '../../common/when_field.dart';

/// Asks for new prices and the day they start. Null if cancelled, or if
/// nothing differs from today's prices.
Future<PlannedPrices?> planPrices(
  BuildContext context, {
  required MenuItem item,
  required DateTime today,
}) => showDialog<PlannedPrices>(
  context: context,
  builder: (_) => _PlanDialog(item: item, today: today),
);

/// "Iced 16oz ₱185.00, Hot 12oz ₱180.00"
String plannedWords(MenuItem item, PlannedPrices plan) => [
  for (final v in item.variants)
    if (plan.prices[v.id] case final p?)
      '${item.variants.length > 1 ? '${v.name} ' : ''}${p.format()}',
].join(', ');

class _PlanDialog extends StatefulWidget {
  const _PlanDialog({required this.item, required this.today});

  final MenuItem item;
  final DateTime today;

  @override
  State<_PlanDialog> createState() => _PlanDialogState();
}

class _PlanDialogState extends State<_PlanDialog> {
  late final DateTime _first = DateTime(
    widget.today.year,
    widget.today.month,
    widget.today.day + 1,
  );
  late DateTime _from = switch (widget.item.planned?.from) {
    final d? when !d.isBefore(_first) => d,
    _ => _first,
  };
  late final _prices = {
    for (final v in widget.item.variants)
      v: TextEditingController(
        text: ((widget.item.planned?.prices[v.id] ?? v.price).centavos / 100)
            .toStringAsFixed(2),
      ),
  };

  @override
  void dispose() {
    for (final c in _prices.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// The prices that change, or null while one cannot be read.
  Map<String, Money>? get _changed {
    final out = <String, Money>{};
    for (final MapEntry(:key, :value) in _prices.entries) {
      final price = parsePesos(value.text);
      if (price == null) return null;
      if (price != key.price) out[key.id] = price;
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final changed = _changed;
    return AlertDialog(
      title: const Text('New prices later'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WhenField(
                label: 'They start on',
                value: _from,
                withTime: false,
                first: _first,
                last: DateTime(_first.year + 1, _first.month, _first.day),
                onChanged: (d) => setState(() => _from = d),
              ),
              for (final MapEntry(key: v, value: field) in _prices.entries)
                Padding(
                  padding: const EdgeInsets.only(top: NahumSpace.md),
                  child: PesoField(
                    controller: field,
                    label: '${v.name}, now ${v.price.format()}',
                    onChanged: () => setState(() {}),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: changed == null || changed.isEmpty
              ? null
              : () => Navigator.pop(
                  context,
                  PlannedPrices(from: _from, prices: changed),
                ),
          child: const Text('Set'),
        ),
      ],
    );
  }
}
