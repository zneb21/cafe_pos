import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

/// An amount as it is typed back into a field: "18.5", "1.2 kg".
String amountText(StockUnit unit, int amount) {
  final s = unit.format(amount);
  return s.replaceFirst(RegExp(' (${unit.symbol}|pcs)\$'), '');
}

/// Types an amount of [unit]; "1.5 kg" and "2 L" work too.
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    required this.unit,
    required this.label,
    this.helper,
    this.onChanged,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final StockUnit unit;
  final String label;
  final String? helper;
  final VoidCallback? onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final typed = controller.text.trim();
    final bad = typed.isNotEmpty && unit.parse(typed) == null;
    // The unit is shown unless it was typed.
    final hasUnit = RegExp('[a-zA-Z]').hasMatch(typed);
    return TextField(
      controller: controller,
      autofocus: autofocus,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        helperMaxLines: 2,
        suffixText: hasUnit ? null : unit.symbol,
        errorText: bad
            ? unit == StockUnit.piece
                  ? 'Type a number'
                  : 'Like 250 or 1.5 ${unit.bigSymbol}'
            : null,
        border: const OutlineInputBorder(),
      ),
      onChanged: (_) => onChanged?.call(),
    );
  }
}

class PesoField extends StatelessWidget {
  const PesoField({
    super.key,
    required this.controller,
    required this.label,
    this.helper,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? helper;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
    decoration: InputDecoration(
      labelText: label,
      helperText: helper,
      helperMaxLines: 2,
      prefixText: '₱ ',
      border: const OutlineInputBorder(),
    ),
    onChanged: (_) => onChanged?.call(),
  );
}

/// Picks an ingredient by typing part of its name.
class IngredientPicker extends StatelessWidget {
  const IngredientPicker({
    super.key,
    required this.ingredients,
    required this.chosen,
    required this.onChanged,
    this.label = 'Ingredient',
  });

  final Iterable<Ingredient> ingredients;
  final String? chosen;
  final ValueChanged<String> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => DropdownMenu<String>(
    initialSelection: chosen,
    expandedInsets: EdgeInsets.zero,
    label: Text(label),
    enableFilter: true,
    requestFocusOnTap: true,
    menuHeight: 320,
    onSelected: (v) {
      if (v != null) onChanged(v);
    },
    dropdownMenuEntries: [
      for (final i in ingredients)
        DropdownMenuEntry(value: i.id, label: i.name),
    ],
  );
}

/// One ingredient and its amount, being edited.
class PartRow {
  PartRow({this.ingredientId, String amount = ''})
    : amount = TextEditingController(text: amount);

  PartRow.of(RecipePart p, RecipeBook book)
    : this(
        ingredientId: p.ingredientId,
        amount: amountText(
          book.ingredients[p.ingredientId]?.unit ?? StockUnit.piece,
          p.amount,
        ),
      );

  String? ingredientId;
  final TextEditingController amount;

  void dispose() => amount.dispose();
}

/// Reads [rows]. Null when one is not finished, or repeats another.
List<RecipePart>? readParts(List<PartRow> rows, RecipeBook book) {
  final parts = <RecipePart>[];
  final seen = <String>{};
  for (final r in rows) {
    final i = book.ingredients[r.ingredientId];
    final amount = i?.unit.parse(r.amount.text);
    if (i == null || amount == null || amount == 0) return null;
    if (!seen.add(i.id)) return null;
    parts.add(RecipePart(i.id, amount));
  }
  return parts;
}

/// A list of ingredients with amounts, for recipes and batches.
class PartsEditor extends StatelessWidget {
  const PartsEditor({
    super.key,
    required this.rows,
    required this.book,
    required this.onChanged,
    this.except,
  });

  final List<PartRow> rows;
  final RecipeBook book;
  final VoidCallback onChanged;

  /// Not offered: a batch cannot be made from itself.
  final String? except;

  @override
  Widget build(BuildContext context) {
    final offered = book.ingredients.values.where((i) => i.id != except);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final seen = <String>{};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in rows)
          Padding(
            key: ObjectKey(r),
            padding: const EdgeInsets.only(top: NahumSpace.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: IngredientPicker(
                        ingredients: offered,
                        chosen: r.ingredientId,
                        onChanged: (id) {
                          r.ingredientId = id;
                          onChanged();
                        },
                      ),
                    ),
                    const SizedBox(width: NahumSpace.sm),
                    Expanded(
                      flex: 2,
                      child: AmountField(
                        controller: r.amount,
                        unit:
                            book.ingredients[r.ingredientId]?.unit ??
                            StockUnit.gram,
                        label: 'Amount',
                        onChanged: onChanged,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Take out',
                      onPressed: () {
                        rows.remove(r);
                        onChanged();
                        // Its field is still on screen until the next frame.
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => r.dispose(),
                        );
                      },
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                if (r.ingredientId != null && !seen.add(r.ingredientId!))
                  Padding(
                    padding: const EdgeInsets.only(top: NahumSpace.xs),
                    child: Text(
                      'Already listed above. Put the whole amount there.',
                      style: text.bodySmall!.copyWith(color: scheme.error),
                    ),
                  ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () {
              rows.add(PartRow());
              onChanged();
            },
            icon: const Icon(Icons.add),
            label: const Text('Add an ingredient'),
          ),
        ),
      ],
    );
  }
}

/// A page of stock work: a title, a column of content, one button.
class StockPage extends StatelessWidget {
  const StockPage({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.bottom,
    this.maxWidth = 640,
  });

  final String title;
  final List<Widget> actions;
  final List<Widget> children;
  final Widget? bottom;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: actions),
    body: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(NahumSpace.md),
                children: children,
              ),
            ),
            if (bottom != null)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(NahumSpace.md),
                  child: SizedBox(width: double.infinity, child: bottom),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// A quiet line of explanation.
class Hint extends StatelessWidget {
  const Hint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}
