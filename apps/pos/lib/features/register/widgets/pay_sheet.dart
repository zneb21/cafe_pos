import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../payment.dart';

/// The result of a finished payment.
final class PaymentResult {
  const PaymentResult({
    required this.tender,
    required this.received,
    this.reference,
  });

  final TenderType tender;
  final Money received;
  final String? reference;
}

/// Opens the payment sheet for [due]. Returns null if cancelled.
Future<PaymentResult?> showPaySheet(
  BuildContext context, {
  required Money due,
}) {
  return showModalBottomSheet<PaymentResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => _PaySheet(due: due),
  );
}

class _PaySheet extends StatefulWidget {
  const _PaySheet({required this.due});

  final Money due;

  @override
  State<_PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends State<_PaySheet> {
  TenderType _tender = TenderType.cash;
  late Money _received = widget.due;
  final _cashField = TextEditingController();
  final _refField = TextEditingController();

  @override
  void dispose() {
    _cashField.dispose();
    _refField.dispose();
    super.dispose();
  }

  Money get _change => _received - widget.due;

  bool get _canFinish => _tender == TenderType.cash
      ? !_change.isNegative
      : _refField.text.trim().length >= 4;

  void _finish() {
    Navigator.pop(
      context,
      PaymentResult(
        tender: _tender,
        received: _tender == TenderType.cash ? _received : widget.due,
        reference: _tender.needsReference ? _refField.text.trim() : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        left: NahumSpace.lg,
        right: NahumSpace.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + NahumSpace.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Amount due', style: text.titleMedium),
            Text(widget.due.format(), style: text.displayMedium!.tabular),
            const SizedBox(height: NahumSpace.lg),
            SegmentedButton<TenderType>(
              segments: [
                for (final t in TenderType.values)
                  ButtonSegment(value: t, label: Text(t.label)),
              ],
              selected: {_tender},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _tender = s.first),
            ),
            const SizedBox(height: NahumSpace.lg),
            if (_tender == TenderType.cash) ...[
              Text('Cash received', style: text.titleMedium),
              const SizedBox(height: NahumSpace.sm),
              Wrap(
                spacing: NahumSpace.sm,
                runSpacing: NahumSpace.sm,
                children: [
                  for (final (i, amount) in quickCashAmounts(
                    widget.due,
                  ).indexed)
                    ChoiceChip(
                      label: Text(i == 0 ? 'Exact' : amount.format()),
                      selected: _received == amount && _cashField.text.isEmpty,
                      showCheckmark: false,
                      onSelected: (_) => setState(() {
                        _cashField.clear();
                        _received = amount;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: NahumSpace.md),
              TextField(
                controller: _cashField,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Other amount',
                  prefixText: '₱ ',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => setState(() {
                  final pesos = double.tryParse(v);
                  _received = pesos == null
                      ? widget.due
                      : Money((pesos * 100).round());
                }),
              ),
              const SizedBox(height: NahumSpace.lg),
              Row(
                children: [
                  Text(
                    _change.isNegative ? 'Short by' : 'Change',
                    style: text.titleLarge,
                  ),
                  const Spacer(),
                  Text(
                    (_change.isNegative ? -_change : _change).format(),
                    style: text.displaySmall!.tabular.copyWith(
                      color: _change.isNegative
                          ? scheme.error
                          : scheme.secondary,
                    ),
                  ),
                ],
              ),
            ] else ...[
              Text(
                'Ask the customer to show their ${_tender.label} receipt, '
                'then type the reference number.',
                style: text.bodyMedium,
              ),
              const SizedBox(height: NahumSpace.md),
              TextField(
                controller: _refField,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Reference number',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ],
            const SizedBox(height: NahumSpace.lg),
            FilledButton(
              onPressed: _canFinish ? _finish : null,
              child: const Text('Complete sale'),
            ),
          ],
        ),
      ),
    );
  }
}
