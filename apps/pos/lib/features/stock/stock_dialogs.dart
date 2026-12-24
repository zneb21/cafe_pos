import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/problem_log.dart';
import 'stock_fields.dart';
import 'stock_providers.dart';

const _wasteReasons = ['Expired', 'Spilled', 'Made wrong', 'Staff drink'];

Future<void> throwAway(BuildContext context, RecipeBook book) =>
    showDialog<void>(
      context: context,
      builder: (_) => _WasteDialog(book: book),
    );

/// [choices] are the ingredients prepared here.
Future<void> makeBatch(BuildContext context, List<Ingredient> choices) =>
    showDialog<void>(
      context: context,
      builder: (_) => _BatchDialog(choices: choices),
    );

/// Runs [work] and closes the dialog with [done], or says it failed.
Future<void> _finish(
  BuildContext context,
  Future<void> Function() work,
  String done,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  try {
    await work();
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(done)));
  } catch (e, s) {
    ProblemLog.add(e, s);
    messenger.showSnackBar(
      const SnackBar(content: Text('Not saved. Try again.')),
    );
  }
}

class _WasteDialog extends ConsumerStatefulWidget {
  const _WasteDialog({required this.book});

  final RecipeBook book;

  @override
  ConsumerState<_WasteDialog> createState() => _WasteDialogState();
}

class _WasteDialogState extends ConsumerState<_WasteDialog> {
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  String? _id;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i = widget.book.ingredients[_id];
    final amount = i?.unit.parse(_amount.text) ?? 0;
    final reason = _reason.text.trim();
    final ready = i != null && amount > 0 && reason.isNotEmpty && !_saving;
    void changed() => setState(() {});
    return AlertDialog(
      title: const Text('Throw away'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: NahumSpace.sm),
              IngredientPicker(
                ingredients: widget.book.ingredients.values,
                chosen: _id,
                label: 'What',
                onChanged: (id) => setState(() => _id = id),
              ),
              const SizedBox(height: NahumSpace.md),
              AmountField(
                controller: _amount,
                unit: i?.unit ?? StockUnit.gram,
                label: 'How much',
                onChanged: changed,
              ),
              const SizedBox(height: NahumSpace.md),
              Wrap(
                spacing: NahumSpace.sm,
                runSpacing: NahumSpace.sm,
                children: [
                  for (final r in _wasteReasons)
                    ChoiceChip(
                      label: Text(r),
                      selected: _reason.text == r,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _reason.text = r),
                    ),
                ],
              ),
              const SizedBox(height: NahumSpace.md),
              TextField(
                controller: _reason,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Why',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => changed(),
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
          onPressed: !ready
              ? null
              : () async {
                  setState(() => _saving = true);
                  await _finish(
                    context,
                    () =>
                        ref.read(stockActionsProvider).waste(i, amount, reason),
                    '${i.unit.format(amount)} of ${i.name} taken off stock.',
                  );
                  if (mounted) setState(() => _saving = false);
                },
          child: const Text('Take off stock'),
        ),
      ],
    );
  }
}

class _BatchDialog extends ConsumerStatefulWidget {
  const _BatchDialog({required this.choices});

  final List<Ingredient> choices;

  @override
  ConsumerState<_BatchDialog> createState() => _BatchDialogState();
}

class _BatchDialogState extends ConsumerState<_BatchDialog> {
  late Ingredient _made = widget.choices.first;
  late final _amount = TextEditingController(text: _usual);
  bool _saving = false;

  String get _usual => amountText(_made.unit, _made.batch!.makes);

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final book = ref.watch(recipeBookProvider).value ?? const RecipeBook();
    final amount = _made.unit.parse(_amount.text) ?? 0;
    final batch = _made.batch!;
    return AlertDialog(
      title: const Text('Make a batch'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: NahumSpace.sm,
                runSpacing: NahumSpace.sm,
                children: [
                  for (final i in widget.choices)
                    ChoiceChip(
                      label: Text(i.name),
                      selected: i.id == _made.id,
                      showCheckmark: false,
                      onSelected: (_) => setState(() {
                        _made = i;
                        _amount.text = _usual;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: NahumSpace.md),
              AmountField(
                controller: _amount,
                unit: _made.unit,
                label: 'How much came out',
                onChanged: () => setState(() {}),
              ),
              const SizedBox(height: NahumSpace.md),
              const Hint('Goes into it:'),
              for (final p in batch.parts)
                if (book.ingredients[p.ingredientId] case final i?)
                  Text(
                    '${i.unit.format((p.amount * amount / batch.makes).round())}'
                    ' of ${i.name}',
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
          onPressed: amount <= 0 || _saving
              ? null
              : () async {
                  setState(() => _saving = true);
                  await _finish(
                    context,
                    () =>
                        ref.read(stockActionsProvider).makeBatch(_made, amount),
                    '${_made.unit.format(amount)} of ${_made.name} added.',
                  );
                  if (mounted) setState(() => _saving = false);
                },
          child: const Text('Add to stock'),
        ),
      ],
    );
  }
}
