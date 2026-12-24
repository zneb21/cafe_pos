import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/problem_log.dart';
import 'stock_fields.dart';
import 'stock_providers.dart';

/// "Oat milk instead of Fresh milk, 18 g more Coffee beans", or null when
/// nothing is set.
String? describeAddOn(List<AddOnPart> parts, RecipeBook book) {
  String name(String id) => book.ingredients[id]?.name ?? 'something removed';
  if (parts.isEmpty) return null;
  return [
    for (final p in parts)
      switch (p) {
        AddsPart() =>
          '${book.ingredients[p.ingredientId]?.unit.format(p.amount) ?? ''} '
              'more ${name(p.ingredientId)}',
        SwapsPart(percent: 0) => 'No ${name(p.from)}',
        SwapsPart() when p.from == p.to => '${p.percent}% of ${name(p.from)}',
        SwapsPart() =>
          '${name(p.to)} instead of ${name(p.from)}'
              '${p.percent == 100 ? '' : ', ${p.percent}%'}',
      },
  ].join(', ');
}

class _Swap {
  _Swap([SwapsPart? p])
    : from = p?.from,
      to = p?.to,
      percent = TextEditingController(text: '${p?.percent ?? 100}');

  String? from;
  String? to;
  final TextEditingController percent;
}

/// What an add-on does to the recipe it goes on.
class AddOnRecipeScreen extends ConsumerStatefulWidget {
  const AddOnRecipeScreen({super.key, required this.modifier});

  final Modifier modifier;

  @override
  ConsumerState<AddOnRecipeScreen> createState() => _AddOnRecipeScreenState();
}

class _AddOnRecipeScreenState extends ConsumerState<AddOnRecipeScreen> {
  late final RecipeBook _book =
      ref.read(recipeBookProvider).value ?? const RecipeBook();
  late final List<AddOnPart> _saved =
      _book.addOns[widget.modifier.id] ?? const [];
  late final _swaps = [for (final p in _saved.whereType<SwapsPart>()) _Swap(p)];
  late final _adds = [
    for (final p in _saved.whereType<AddsPart>())
      PartRow.of(RecipePart(p.ingredientId, p.amount), _book),
  ];
  String? _error;

  @override
  void dispose() {
    for (final s in _swaps) {
      s.percent.dispose();
    }
    for (final a in _adds) {
      a.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final adds = readParts(_adds, _book);
    final swaps = <SwapsPart>[];
    for (final s in _swaps) {
      final percent = int.tryParse(s.percent.text.trim());
      if (s.from == null ||
          s.to == null ||
          percent == null ||
          percent < 0 ||
          percent > 1000) {
        return setState(() => _error = 'Finish every line, or take it out.');
      }
      swaps.add(SwapsPart(from: s.from!, to: s.to!, percent: percent));
    }
    if (adds == null) {
      return setState(() => _error = 'Finish every line, or take it out.');
    }
    try {
      await ref.read(stockActionsProvider).saveAddOn(widget.modifier, [
        ...swaps,
        for (final a in adds) AddsPart(a.ingredientId, a.amount),
      ]);
      if (mounted) Navigator.pop(context);
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (mounted) setState(() => _error = 'Not saved. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final all = _book.ingredients.values;
    return StockPage(
      title: widget.modifier.name,
      actions: [BarSave(onPressed: _save)],
      children: [
        if (_error != null) ...[
          Text(_error!, style: text.bodyLarge!.copyWith(color: scheme.error)),
          const SizedBox(height: NahumSpace.md),
        ],
        Text('Uses more', style: text.titleMedium),
        const Hint('Like an extra shot, or cream on top.'),
        PartsEditor(
          rows: _adds,
          book: _book,
          onChanged: () => setState(() => _error = null),
        ),
        const SizedBox(height: NahumSpace.lg),
        Text('Replaces or changes', style: text.titleMedium),
        const Hint(
          'Oat milk instead of fresh milk is 100%. For "less ice", choose ice '
          'twice and 50%. For "no ice", 0%.',
        ),
        for (final s in _swaps)
          Padding(
            key: ObjectKey(s),
            padding: const EdgeInsets.only(top: NahumSpace.md),
            child: Column(
              children: [
                IngredientPicker(
                  ingredients: all,
                  chosen: s.from,
                  label: 'Instead of',
                  onChanged: (id) => setState(() => s.from = id),
                ),
                const SizedBox(height: NahumSpace.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: IngredientPicker(
                        ingredients: all,
                        chosen: s.to,
                        label: 'Use',
                        onChanged: (id) => setState(() => s.to = id),
                      ),
                    ),
                    const SizedBox(width: NahumSpace.sm),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: s.percent,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'As much',
                          suffixText: '%',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Take out',
                      onPressed: () {
                        setState(() => _swaps.remove(s));
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => s.percent.dispose(),
                        );
                      },
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => _swaps.add(_Swap())),
            icon: const Icon(Icons.add),
            label: const Text('Add a change'),
          ),
        ),
      ],
    );
  }
}
