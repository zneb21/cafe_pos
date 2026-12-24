import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/forms.dart';
import '../../common/problem.dart';
import '../../common/range_bar.dart';
import 'stock_providers.dart';

/// Where stock went over some days: what the recipes say orders used, and
/// what counting found missing.
class StockUseScreen extends ConsumerWidget {
  const StockUseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final use = ref.watch(stockUseProvider);
    final book = ref.watch(recipeBookProvider).value ?? const RecipeBook();
    return Scaffold(
      appBar: AppBar(title: const Text('Where it went')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RangeBar(provider: stockRangeProvider),
          Expanded(
            child: use.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => LoadProblem(
                'Could not work this out.',
                error: e,
                stack: s,
                onRetry: () => ref.invalidate(stockUseProvider),
              ),
              data: (all) {
                final shown =
                    [
                      for (final u in all.values)
                        if (u.moved.isNotEmpty)
                          if (book.ingredients[u.ingredientId] case final i?)
                            (i, u),
                    ]..sort((a, b) {
                      // The costliest gaps first.
                      final by = b.$2.missingValue.centavos.abs().compareTo(
                        a.$2.missingValue.centavos.abs(),
                      );
                      return by != 0 ? by : a.$1.name.compareTo(b.$1.name);
                    });
                if (shown.isEmpty) {
                  return const EmptyNote(title: 'No stock moved in these days');
                }
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: ListView(
                      padding: const EdgeInsets.all(NahumSpace.md),
                      children: [
                        const Hint(
                          '"Missing" is what counting found gone beyond the '
                          'recipes and what was thrown away.',
                        ),
                        for (final (i, u) in shown) _Use(i, u),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Use extends StatelessWidget {
  const _Use(this.i, this.use);

  final Ingredient i;
  final IngredientUse use;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final u = use;
    final f = i.unit.format;
    final facts = [
      ('Start', u.opening + u.of(StockMovementKind.opening)),
      ('Delivered', u.of(StockMovementKind.delivery)),
      ('Made', u.of(StockMovementKind.batchMade)),
      ('Orders, by recipe', u.expected),
      ('Batches', -u.of(StockMovementKind.batchUsed)),
      ('Thrown away', u.wasted),
      ('End', u.closing),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(i.name, style: text.titleMedium)),
              if (u.missing != 0)
                Text(
                  [
                    '${f(u.missing.abs())} '
                        '${u.missing > 0 ? 'missing' : 'extra'}',
                    if (!u.missingValue.isZero)
                      Money(u.missingValue.centavos.abs()).format(),
                  ].join('  ·  '),
                  style: text.titleMedium!.tabular.copyWith(
                    color: u.missing > 0 ? scheme.error : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: NahumSpace.xs),
          Wrap(
            spacing: NahumSpace.md,
            runSpacing: 2,
            children: [
              for (final (n, (label, amount)) in facts.indexed)
                if (amount != 0 || n == 0 || n == facts.length - 1)
                  Text('$label ${f(amount)}', style: text.bodyMedium!.tabular),
            ],
          ),
        ],
      ),
    );
  }
}
