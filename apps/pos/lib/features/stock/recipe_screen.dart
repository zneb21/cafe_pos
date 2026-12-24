import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/forms.dart';
import '../../data/problem_log.dart';
import '../register/menu_provider.dart';
import '../settings/settings_providers.dart';
import 'recipes_screen.dart';
import 'stock_fields.dart';
import 'stock_providers.dart';

/// What goes into each size of one item.
class RecipeScreen extends ConsumerStatefulWidget {
  const RecipeScreen({super.key, required this.item});

  final MenuItem item;

  @override
  ConsumerState<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends ConsumerState<RecipeScreen> {
  late final RecipeBook _book =
      ref.read(recipeBookProvider).value ?? const RecipeBook();
  late final Map<String, List<PartRow>> _rows = {
    for (final v in widget.item.variants)
      v.id: _from((itemId: widget.item.id, variantId: v.id)),
  };
  late Variant _size = widget.item.variants.first;
  final _old = <PartRow>[];
  String? _error;

  List<PartRow> _from(RecipeKey key) => [
    for (final p in _book.recipes[key] ?? const <RecipePart>[])
      PartRow.of(p, _book),
  ];

  @override
  void dispose() {
    for (final r in [..._rows.values.expand((r) => r), ..._old]) {
      r.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final recipes = <Variant, List<RecipePart>>{};
    for (final v in widget.item.variants) {
      final parts = readParts(_rows[v.id]!, _book);
      if (parts == null) {
        return setState(() {
          _size = v;
          _error =
              '${v.name}: every line needs an ingredient and an amount, once.';
        });
      }
      final was = _book.recipes[(itemId: widget.item.id, variantId: v.id)];
      if (!_same(parts, was ?? const [])) recipes[v] = parts;
    }
    try {
      for (final MapEntry(key: size, value: parts) in recipes.entries) {
        await ref
            .read(stockActionsProvider)
            .saveRecipe(widget.item, size, parts);
      }
      if (mounted) Navigator.pop(context);
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (mounted) setState(() => _error = 'Not saved. Try again.');
    }
  }

  static bool _same(List<RecipePart> a, List<RecipePart> b) =>
      a.length == b.length &&
      a.indexed.every(
        (p) =>
            p.$2.ingredientId == b[p.$1].ingredientId &&
            p.$2.amount == b[p.$1].amount,
      );

  /// Starts this size from another one's recipe.
  Future<void> _copy() async {
    final menu = ref.read(menuProvider).value;
    final choices = [
      // This item's other sizes as they are on screen come first.
      for (final v in widget.item.variants)
        if (v.id != _size.id && _rows[v.id]!.isNotEmpty)
          (
            name: v.name,
            rows: [
              for (final r in _rows[v.id]!)
                PartRow(ingredientId: r.ingredientId, amount: r.amount.text),
            ],
          ),
      for (final i in menu?.items ?? const <MenuItem>[])
        if (i.id != widget.item.id)
          for (final v in i.variants)
            if (_book.hasRecipe(i.id, v.id))
              (
                name: i.variants.length > 1 ? '${i.name}, ${v.name}' : i.name,
                rows: _from((itemId: i.id, variantId: v.id)),
              ),
    ];
    final picked = await showDialog<List<PartRow>>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Copy from'),
        children: [
          if (choices.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: NahumSpace.lg),
              child: Text('No other recipes yet.'),
            ),
          for (final c in choices)
            SimpleDialogOption(
              padding: const EdgeInsets.symmetric(
                horizontal: NahumSpace.lg,
                vertical: 14,
              ),
              onPressed: () => Navigator.pop(context, c.rows),
              child: Text(c.name),
            ),
        ],
      ),
    );
    for (final c in choices) {
      if (c.rows != picked) _old.addAll(c.rows);
    }
    if (picked == null || !mounted) return;
    setState(() {
      _old.addAll(_rows[_size.id]!);
      _rows[_size.id] = picked;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final vat =
        ref.watch(cafeSettingsProvider).value?.vatStatus ??
        VatStatus.vatRegistered;
    final rows = _rows[_size.id]!;
    final parts = readParts(rows, _book);
    final now = RecipeBook(
      ingredients: _book.ingredients,
      recipes: {(itemId: widget.item.id, variantId: _size.id): ?parts},
    );
    final unpriced = [
      for (final p in parts ?? const <RecipePart>[])
        if (_book.ingredients[p.ingredientId]?.cost == null)
          _book.ingredients[p.ingredientId]!.name,
    ];
    return FormPage(
      title: widget.item.name,
      actions: [BarSave(onPressed: _save)],
      children: [
        if (_error != null) ...[
          Text(_error!, style: text.bodyLarge!.copyWith(color: scheme.error)),
          const SizedBox(height: NahumSpace.md),
        ],
        if (widget.item.variants.length > 1)
          Wrap(
            spacing: NahumSpace.sm,
            runSpacing: NahumSpace.sm,
            children: [
              for (final v in widget.item.variants)
                ChoiceChip(
                  label: Text(v.name),
                  selected: v == _size,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _size = v),
                ),
            ],
          ),
        const SizedBox(height: NahumSpace.md),
        Text('${_size.price.format()} on the menu', style: text.titleMedium),
        Hint(
          marginText(now, widget.item, _size, vat) ??
              (unpriced.isEmpty
                  ? 'List what goes into one, with its cup, lid and straw.'
                  : 'No price yet for ${unpriced.join(', ')}.'),
        ),
        const SizedBox(height: NahumSpace.sm),
        PartsEditor(
          key: ValueKey((_size.id, rows)),
          rows: rows,
          book: _book,
          onChanged: () => setState(() => _error = null),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _copy,
            icon: const Icon(Icons.copy),
            label: const Text('Copy from another size or item'),
          ),
        ),
      ],
    );
  }
}
