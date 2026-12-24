import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../data/problem_log.dart';
import 'stock_fields.dart';
import 'stock_providers.dart';
import 'suppliers_screen.dart';

class _Row {
  String? id;
  final amount = TextEditingController();
  final paid = TextEditingController();

  /// Reads the amount: a number of packs when it comes in packs, unless a
  /// unit was typed.
  int? read(Ingredient i) {
    final typed = amount.text.trim();
    final pack = i.packSize;
    if (pack != null && !RegExp('[a-zA-Z]').hasMatch(typed)) {
      final packs = StockUnit.piece.parse(typed);
      return packs == null ? null : packs * pack ~/ StockUnit.one;
    }
    return i.unit.parse(typed);
  }

  void dispose() {
    amount.dispose();
    paid.dispose();
  }
}

/// Puts a delivery on the shelf from its receipt: what came, how much and
/// what was paid. The expense is recorded in the same step.
class ReceiveScreen extends ConsumerStatefulWidget {
  const ReceiveScreen({super.key});

  @override
  ConsumerState<ReceiveScreen> createState() => _ReceiveScreenState();
}

class _ReceiveScreenState extends ConsumerState<ReceiveScreen> {
  final _rows = [_Row()];
  Supplier? _supplier;
  bool _fromDrawer = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  /// Null until every line is finished.
  List<DeliveryLine>? _lines(RecipeBook book) {
    final lines = <DeliveryLine>[];
    for (final r in _rows) {
      final i = book.ingredients[r.id];
      final amount = i == null ? null : r.read(i);
      final paid = parsePesos(r.paid.text);
      if (amount == null || amount == 0 || paid == null) return null;
      lines.add(DeliveryLine(ingredientId: i!.id, amount: amount, paid: paid));
    }
    return lines.isEmpty ? null : lines;
  }

  Future<void> _save(List<DeliveryLine> lines) async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(stockActionsProvider)
          .receive(lines: lines, supplier: _supplier, fromDrawer: _fromDrawer);
      if (mounted) Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('Delivery added to stock.')),
      );
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('The delivery was not saved. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = ref.watch(recipeBookProvider).value ?? const RecipeBook();
    final suppliers = ref.watch(suppliersProvider).value ?? const <Supplier>[];
    final text = Theme.of(context).textTheme;
    final lines = _lines(book);
    final total = Money.sum(
      _rows.map((r) => parsePesos(r.paid.text) ?? Money.zero),
    );
    void changed() => setState(() {});
    return StockPage(
      title: 'Receive a delivery',
      bottom: FilledButton(
        onPressed: lines == null || _saving ? null : () => _save(lines),
        child: Text(
          total.isZero ? 'Add to stock' : 'Add to stock  ·  ${total.format()}',
        ),
      ),
      children: [
        Wrap(
          spacing: NahumSpace.sm,
          runSpacing: NahumSpace.sm,
          children: [
            for (final s in suppliers)
              ChoiceChip(
                label: Text(s.name),
                selected: _supplier?.id == s.id,
                showCheckmark: false,
                onSelected: (on) => setState(() => _supplier = on ? s : null),
              ),
            ActionChip(
              avatar: const Icon(Icons.add),
              label: const Text('Supplier'),
              onPressed: () async {
                final s = await editSupplier(context, null);
                if (s != null) setState(() => _supplier = s);
              },
            ),
          ],
        ),
        for (final (n, r) in _rows.indexed)
          Padding(
            key: ObjectKey(r),
            padding: const EdgeInsets.only(top: NahumSpace.lg),
            child: _line(book, r, n, changed),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => _rows.add(_Row())),
            icon: const Icon(Icons.add),
            label: const Text('Another item'),
          ),
        ),
        const SizedBox(height: NahumSpace.md),
        Text('Paid with', style: text.titleMedium),
        const SizedBox(height: NahumSpace.sm),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Other money')),
            ButtonSegment(value: true, label: Text('Cash drawer')),
          ],
          selected: {_fromDrawer},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _fromDrawer = s.first),
        ),
        const SizedBox(height: NahumSpace.sm),
        Hint(
          _fromDrawer
              ? 'Saved as an expense, and lowers the cash expected at closing.'
              : 'Saved as an expense.',
        ),
      ],
    );
  }

  Widget _line(RecipeBook book, _Row r, int n, VoidCallback changed) {
    final i = book.ingredients[r.id];
    final pack = i?.packSize;
    final amount = i == null ? null : r.read(i);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: IngredientPicker(
                ingredients: book.ingredients.values,
                chosen: r.id,
                label: 'Item ${n + 1}',
                onChanged: (id) => setState(() => r.id = id),
              ),
            ),
            if (_rows.length > 1)
              IconButton(
                tooltip: 'Take out item ${n + 1}',
                onPressed: () {
                  setState(() => _rows.remove(r));
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => r.dispose(),
                  );
                },
                icon: const Icon(Icons.close),
              ),
          ],
        ),
        const SizedBox(height: NahumSpace.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: pack == null
                  ? AmountField(
                      controller: r.amount,
                      unit: i?.unit ?? StockUnit.gram,
                      label: 'How much',
                      onChanged: changed,
                    )
                  : TextField(
                      controller: r.amount,
                      decoration: InputDecoration(
                        labelText:
                            'How many × '
                            '${i!.packName.isEmpty ? i.unit.format(pack) : i.packName}',
                        helperText: amount == null
                            ? null
                            : '= ${i.unit.format(amount)}',
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (_) => changed(),
                    ),
            ),
            const SizedBox(width: NahumSpace.sm),
            Expanded(
              child: PesoField(
                controller: r.paid,
                label: 'Paid for all of it',
                onChanged: changed,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
