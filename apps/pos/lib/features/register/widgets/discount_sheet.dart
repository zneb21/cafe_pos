import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

/// What the sheet returns: a discount to apply, or a request to remove it.
final class DiscountResult {
  const DiscountResult(this.discount);

  /// Null removes the current discount.
  final OrderDiscount? discount;
}

/// Statutory discounts offered at the counter. Solo parent is left out:
/// its 10% covers baby needs, not café food.
const counterDiscountTypes = [
  SpecialDiscountType.seniorCitizen,
  SpecialDiscountType.pwd,
  SpecialDiscountType.naac,
  SpecialDiscountType.medalOfValor,
];

Future<DiscountResult?> showDiscountSheet(
  BuildContext context, {
  required List<OrderLine> lines,
  OrderDiscount? current,
  VatStatus vatStatus = VatStatus.vatRegistered,
}) {
  return showModalBottomSheet<DiscountResult>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 600),
    builder: (_) =>
        _DiscountSheet(lines: lines, current: current, vatStatus: vatStatus),
  );
}

enum _Kind { statutory, manual }

enum _Basis { whole, shared, items }

class _HolderFields {
  _HolderFields({DiscountHolder? from})
    : type = from?.type ?? SpecialDiscountType.seniorCitizen,
      id = TextEditingController(text: from?.idNumber),
      name = TextEditingController(text: from?.name);

  SpecialDiscountType type;
  final TextEditingController id;
  final TextEditingController name;

  DiscountHolder build() =>
      DiscountHolder(type: type, idNumber: id.text, name: name.text);

  void dispose() {
    id.dispose();
    name.dispose();
  }
}

class _DiscountSheet extends StatefulWidget {
  const _DiscountSheet({
    required this.lines,
    required this.vatStatus,
    this.current,
  });

  final VatStatus vatStatus;

  final List<OrderLine> lines;
  final OrderDiscount? current;

  @override
  State<_DiscountSheet> createState() => _DiscountSheetState();
}

class _DiscountSheetState extends State<_DiscountSheet> {
  late _Kind _kind = widget.current is ManualDiscount
      ? _Kind.manual
      : _Kind.statutory;

  // Senior / PWD
  late final List<_HolderFields> _holders = switch (widget.current) {
    final StatutoryDiscount d => [
      for (final h in d.holders) _HolderFields(from: h),
    ],
    _ => [_HolderFields()],
  };
  late _Basis _basis = switch (widget.current) {
    StatutoryDiscount(lineIndexes: != null) => _Basis.items,
    StatutoryDiscount(diners: != null) => _Basis.shared,
    _ => _Basis.whole,
  };
  late int _diners = switch (widget.current) {
    StatutoryDiscount(:final diners?) => diners,
    _ => 2,
  };
  late final Set<int> _items = switch (widget.current) {
    StatutoryDiscount(:final lineIndexes?) => {...lineIndexes},
    _ => <int>{},
  };

  // Promo / other
  late ManualDiscountKind _manualKind = switch (widget.current) {
    final ManualDiscount d => d.kind,
    _ => ManualDiscountKind.promo,
  };
  late bool _percent = switch (widget.current) {
    final ManualDiscount d => d.percentBasisPoints != null,
    _ => true,
  };
  late final _value = TextEditingController(
    text: switch (widget.current) {
      ManualDiscount(:final percentBasisPoints?) => _plain(
        percentBasisPoints / 100,
      ),
      ManualDiscount(:final amount?) => _plain(amount.centavos / 100),
      _ => '',
    },
  );
  late final _reason = TextEditingController(
    text: switch (widget.current) {
      final ManualDiscount d => d.reason,
      _ => '',
    },
  );

  static String _plain(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

  @override
  void dispose() {
    for (final h in _holders) {
      h.dispose();
    }
    _value.dispose();
    _reason.dispose();
    super.dispose();
  }

  int get _minDiners => _holders.length + 1;

  /// The discount as entered, or null while something is missing.
  OrderDiscount? get _discount {
    try {
      if (_kind == _Kind.statutory) {
        if (_basis == _Basis.items && _items.isEmpty) return null;
        return StatutoryDiscount(
          holders: [for (final h in _holders) h.build()],
          diners: _basis == _Basis.shared ? _diners : null,
          lineIndexes: _basis == _Basis.items
              ? (_items.toList()..sort())
              : null,
        );
      }
      final value = double.tryParse(_value.text);
      if (value == null || value <= 0) return null;
      return ManualDiscount(
        kind: _manualKind,
        reason: _reason.text,
        percentBasisPoints: _percent ? (value * 100).round() : null,
        amount: _percent ? null : Money((value * 100).round()),
      );
    } on ArgumentError {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final discount = _discount;
    final bill = billFor(widget.lines, discount, vatStatus: widget.vatStatus);
    final off = bill.grossSales - bill.amountDue;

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
            Text('Discount', style: text.headlineSmall),
            const SizedBox(height: NahumSpace.md),
            SegmentedButton<_Kind>(
              segments: const [
                ButtonSegment(
                  value: _Kind.statutory,
                  label: Text('Senior / PWD'),
                ),
                ButtonSegment(
                  value: _Kind.manual,
                  label: Text('Promo / other'),
                ),
              ],
              selected: {_kind},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
            const SizedBox(height: NahumSpace.lg),
            if (_kind == _Kind.statutory)
              ..._statutory(context)
            else
              ..._manual(context),
            const SizedBox(height: NahumSpace.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    discount != null
                        ? 'Takes off'
                        : _kind == _Kind.statutory
                        ? 'Tick the items that are theirs'
                        : 'How much off?',
                    style: text.titleMedium,
                  ),
                ),
                Text(
                  discount == null ? '' : off.format(),
                  style: text.titleMedium!.tabular,
                ),
              ],
            ),
            if (discount != null)
              Row(
                children: [
                  Expanded(child: Text('New total', style: text.titleLarge)),
                  Text(
                    bill.amountDue.format(),
                    style: text.headlineSmall!.tabular,
                  ),
                ],
              ),
            const SizedBox(height: NahumSpace.md),
            FilledButton(
              onPressed: discount == null
                  ? null
                  : () => // Read again: the ID, name and reason may have been typed since.
                        Navigator.pop(context, DiscountResult(_discount)),
              child: const Text('Apply discount'),
            ),
            if (widget.current != null) ...[
              const SizedBox(height: NahumSpace.sm),
              TextButton(
                onPressed: () =>
                    Navigator.pop(context, const DiscountResult(null)),
                child: const Text('Remove discount'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _statutory(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return [
      for (final (i, h) in _holders.indexed) ...[
        if (i > 0) const SizedBox(height: NahumSpace.lg),
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: NahumSpace.sm,
                runSpacing: NahumSpace.sm,
                children: [
                  for (final t in counterDiscountTypes)
                    ChoiceChip(
                      label: Text(t.code),
                      tooltip: t.label,
                      selected: h.type == t,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => h.type = t),
                    ),
                ],
              ),
            ),
            if (_holders.length > 1)
              IconButton(
                tooltip: 'Remove this ID',
                onPressed: () => setState(() {
                  _holders.removeAt(i).dispose();
                  if (_diners < _minDiners) _diners = _minDiners;
                }),
                icon: const Icon(Icons.close),
              ),
          ],
        ),
        const SizedBox(height: NahumSpace.sm),
        LayoutBuilder(
          builder: (context, box) {
            final fields = [
              TextField(
                controller: h.id,
                decoration: const InputDecoration(
                  labelText: 'ID number (optional)',
                ),
              ),
              TextField(
                controller: h.name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Name (optional)'),
              ),
            ];
            final scale = MediaQuery.textScalerOf(context).scale(1);
            return box.maxWidth < 440 * scale
                ? Column(spacing: NahumSpace.sm, children: fields)
                : Row(
                    spacing: NahumSpace.sm,
                    children: [for (final f in fields) Expanded(child: f)],
                  );
          },
        ),
      ],
      const SizedBox(height: NahumSpace.xs),
      Text(
        'You can skip these. The BIR may ask for them later, so write them '
        'in the booklet when you can.',
        style: text.bodySmall!.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => setState(() {
            _holders.add(_HolderFields());
            if (_diners < _minDiners) _diners = _minDiners;
          }),
          icon: const Icon(Icons.add),
          label: const Text('Another ID'),
        ),
      ),
      const SizedBox(height: NahumSpace.sm),
      Text('Whose order is it?', style: text.titleSmall),
      RadioGroup<_Basis>(
        groupValue: _basis,
        onChanged: (b) => setState(() => _basis = b ?? _basis),
        child: Column(
          children: [
            RadioListTile(
              value: _Basis.whole,
              contentPadding: EdgeInsets.zero,
              title: Text(
                _holders.length == 1
                    ? 'All of it is theirs'
                    : 'All of it is theirs, shared among them',
              ),
            ),
            RadioListTile(
              value: _Basis.shared,
              contentPadding: EdgeInsets.zero,
              title: const Text('Shared with others at the table'),
            ),
            RadioListTile(
              value: _Basis.items,
              contentPadding: EdgeInsets.zero,
              title: const Text('Only some items are theirs'),
            ),
          ],
        ),
      ),
      if (_basis == _Basis.shared)
        Row(
          children: [
            Expanded(
              child: Text('People sharing the bill', style: text.bodyLarge),
            ),
            IconButton.outlined(
              tooltip: 'Fewer people',
              onPressed: _diners > _minDiners
                  ? () => setState(() => _diners--)
                  : null,
              icon: const Icon(Icons.remove),
            ),
            SizedBox(
              width: 48,
              child: Text(
                '$_diners',
                textAlign: TextAlign.center,
                style: text.titleLarge,
              ),
            ),
            IconButton.outlined(
              tooltip: 'More people',
              onPressed: () => setState(() => _diners++),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      if (_basis == _Basis.items)
        for (final (i, line) in widget.lines.indexed)
          CheckboxListTile(
            value: _items.contains(i),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              '${line.quantity}× ${line.item.name}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            secondary: Text(line.total.format()),
            onChanged: (v) => setState(() {
              if (v ?? false) {
                _items.add(i);
              } else {
                _items.remove(i);
              }
            }),
          ),
    ];
  }

  List<Widget> _manual(BuildContext context) {
    return [
      Wrap(
        spacing: NahumSpace.sm,
        runSpacing: NahumSpace.sm,
        children: [
          for (final k in ManualDiscountKind.chosen)
            ChoiceChip(
              label: Text(k.label),
              selected: _manualKind == k,
              showCheckmark: false,
              onSelected: (_) => setState(() => _manualKind = k),
            ),
        ],
      ),
      const SizedBox(height: NahumSpace.md),
      Wrap(
        spacing: NahumSpace.sm,
        runSpacing: NahumSpace.sm,
        children: [
          for (final p in const [5, 10, 15, 20, 50])
            ChoiceChip(
              label: Text('$p%'),
              selected: _percent && double.tryParse(_value.text) == p,
              showCheckmark: false,
              onSelected: (_) => setState(() {
                _percent = true;
                _value.text = '$p';
              }),
            ),
        ],
      ),
      const SizedBox(height: NahumSpace.md),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _value,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              decoration: InputDecoration(
                labelText: _percent ? 'Percent off' : 'Amount off',
                prefixText: _percent ? null : '₱ ',
                suffixText: _percent ? '%' : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: NahumSpace.sm),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('%')),
              ButtonSegment(value: false, label: Text('₱')),
            ],
            selected: {_percent},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _percent = s.first),
          ),
        ],
      ),
      const SizedBox(height: NahumSpace.md),
      TextField(
        controller: _reason,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Reason (optional)',
          hintText: 'e.g. Opening week promo',
        ),
      ),
    ];
  }
}
