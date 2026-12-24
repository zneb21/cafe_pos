import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/problem.dart';
import '../staff/staff_providers.dart';
import 'count_screen.dart';
import 'ingredient_screen.dart';
import 'receive_screen.dart';
import 'recipes_screen.dart';
import 'shopping_list_screen.dart';
import 'stock_dialogs.dart';
import 'stock_providers.dart';
import 'stock_use_screen.dart';
import 'suppliers_screen.dart';

/// Names most cafés need, to save typing. Only names and units: amounts
/// and prices are the café's own.
const commonIngredients = [
  Ingredient(id: 'coffee-beans', name: 'Coffee beans', unit: StockUnit.gram),
  Ingredient(id: 'fresh-milk', name: 'Fresh milk', unit: StockUnit.milliliter),
  Ingredient(id: 'oat-milk', name: 'Oat milk', unit: StockUnit.milliliter),
  Ingredient(
    id: 'condensed-milk',
    name: 'Condensed milk',
    unit: StockUnit.milliliter,
  ),
  Ingredient(id: 'cream', name: 'Whipping cream', unit: StockUnit.milliliter),
  Ingredient(id: 'matcha', name: 'Matcha powder', unit: StockUnit.gram),
  Ingredient(id: 'cocoa', name: 'Cocoa powder', unit: StockUnit.gram),
  Ingredient(
    id: 'sugar-syrup',
    name: 'Sugar syrup',
    unit: StockUnit.milliliter,
  ),
  Ingredient(id: 'vanilla', name: 'Vanilla syrup', unit: StockUnit.milliliter),
  Ingredient(id: 'ice', name: 'Ice', unit: StockUnit.gram),
  Ingredient(id: 'cup-cold-16', name: 'Cold cup 16oz', unit: StockUnit.piece),
  Ingredient(id: 'cup-cold-12', name: 'Cold cup 12oz', unit: StockUnit.piece),
  Ingredient(id: 'cup-hot-12', name: 'Hot cup 12oz', unit: StockUnit.piece),
  Ingredient(id: 'cup-hot-8', name: 'Hot cup 8oz', unit: StockUnit.piece),
  Ingredient(id: 'lid', name: 'Lid', unit: StockUnit.piece),
  Ingredient(id: 'straw', name: 'Straw', unit: StockUnit.piece),
];

/// What is on the shelf, what is running low, and everything that changes
/// it.
class StockScreen extends ConsumerWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(recipeBookProvider);
    final owner = ref.watch(currentStaffProvider)?.role.canEditMenu ?? false;
    void open(Widget screen) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock'),
        actions: [
          if (owner) ...[
            BarAction(
              icon: Icons.menu_book_outlined,
              label: 'Recipes and costs',
              onPressed: () => open(const RecipesScreen()),
            ),
            MenuAnchor(
              builder: (context, menu, _) => IconButton(
                tooltip: 'More',
                icon: const Icon(Icons.more_vert),
                onPressed: () => menu.isOpen ? menu.close() : menu.open(),
              ),
              menuChildren: [
                MenuItemButton(
                  leadingIcon: const Icon(Icons.query_stats),
                  onPressed: () => open(const StockUseScreen()),
                  child: const Text('Where it went'),
                ),
                MenuItemButton(
                  leadingIcon: const Icon(Icons.local_shipping_outlined),
                  onPressed: () => open(const SuppliersScreen()),
                  child: const Text('Suppliers'),
                ),
              ],
            ),
          ],
          const SizedBox(width: NahumSpace.sm),
        ],
      ),
      floatingActionButton: owner
          ? FloatingActionButton.extended(
              onPressed: () => open(const IngredientScreen()),
              icon: const Icon(Icons.add),
              label: const Text('Add ingredient'),
            )
          : null,
      body: book.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => LoadProblem(
          'Could not load the stock.',
          error: e,
          stack: s,
          onRetry: () => ref.invalidate(recipeBookProvider),
        ),
        data: (b) => b.ingredients.isEmpty
            ? EmptyNote(
                title: 'No ingredients yet',
                body: owner
                    ? 'Start with what matters most, like beans, milk and '
                          'cups. Everything keeps selling while you fill in '
                          'the rest.'
                    : 'Ask the owner or a manager to add them.',
                action: owner
                    ? FilledButton(
                        onPressed: () => ref
                            .read(stockActionsProvider)
                            .addCommon(commonIngredients),
                        child: const Text('Add common café items'),
                      )
                    : null,
              )
            : _Shelf(book: b, owner: owner, open: open),
      ),
    );
  }
}

class _Shelf extends StatelessWidget {
  const _Shelf({required this.book, required this.owner, required this.open});

  final RecipeBook book;
  final bool owner;
  final void Function(Widget) open;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final all = book.ingredients.values;
    final low = [
      for (final i in all)
        if (i.isLow) i,
    ];
    final batches = [
      for (final i in all)
        if (i.batch?.parts.isNotEmpty ?? false) i,
    ];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            NahumSpace.md,
            NahumSpace.sm,
            NahumSpace.md,
            96,
          ),
          children: [
            Wrap(
              spacing: NahumSpace.sm,
              runSpacing: NahumSpace.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (owner)
                  FilledButton.icon(
                    onPressed: () => open(const ReceiveScreen()),
                    icon: const Icon(Icons.local_shipping_outlined),
                    label: const Text('Receive a delivery'),
                  ),
                OutlinedButton(
                  onPressed: () => open(const CountScreen()),
                  child: const Text('Count'),
                ),
                OutlinedButton(
                  onPressed: () => throwAway(context, book),
                  child: const Text('Throw away'),
                ),
                if (batches.isNotEmpty)
                  OutlinedButton(
                    onPressed: () => makeBatch(context, batches),
                    child: const Text('Make a batch'),
                  ),
                if (low.isNotEmpty)
                  OutlinedButton(
                    onPressed: () => open(const ShoppingListScreen()),
                    child: const Text('Shopping list'),
                  ),
              ],
            ),
            if (low.isNotEmpty) ...[
              const SizedBox(height: NahumSpace.lg),
              Text('Running low', style: text.titleLarge),
              for (final i in low) _row(context, i),
            ],
            const SizedBox(height: NahumSpace.lg),
            Text(
              low.isEmpty ? 'On the shelf' : 'Everything else',
              style: text.titleLarge,
            ),
            for (final i in all)
              if (!i.isLow) _row(context, i),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, Ingredient i) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final cost = i.cost;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: i.isLow
          ? Icon(Icons.warning_amber_rounded, color: scheme.tertiary)
          : null,
      title: Text(i.name),
      subtitle: switch ((i.onHand < 0, owner && cost != null)) {
        (true, _) => const Text('More was used than recorded. Count it.'),
        (_, true) => Text(priceText(i.unit, cost!)),
        _ => null,
      },
      trailing: Text(
        i.unit.format(i.onHand),
        style: text.titleMedium!.tabular.copyWith(
          color: i.onHand < 0 ? scheme.error : null,
        ),
      ),
      onTap: owner ? () => open(IngredientScreen(id: i.id)) : null,
    );
  }
}
