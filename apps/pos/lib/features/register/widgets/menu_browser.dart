import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../menu_provider.dart';

/// Vertical list of categories for tablets and desktops.
class CategoryRail extends ConsumerWidget {
  const CategoryRail({super.key, required this.catalog});

  final MenuCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected =
        ref.watch(selectedCategoryProvider) ?? catalog.categories.first.id;
    final searching = ref.watch(searchQueryProvider).isNotEmpty;
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: NahumSpace.sm),
      children: [
        for (final c in catalog.categories)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: NahumSpace.sm,
              vertical: 2,
            ),
            child: _CategoryButton(
              label: c.name,
              selected: !searching && c.id == selected,
              onTap: () {
                ref.read(searchQueryProvider.notifier).clear();
                ref.read(selectedCategoryProvider.notifier).select(c.id);
              },
              scheme: scheme,
            ),
          ),
      ],
    );
  }
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.scheme,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      borderRadius: const BorderRadius.all(NahumRadius.small),
      child: AnimatedContainer(
        duration: NahumMotion.fast,
        curve: NahumMotion.easeOut,
        constraints: const BoxConstraints(minHeight: NahumTargets.min),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: NahumSpace.md),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: const BorderRadius.all(NahumRadius.small),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: selected ? scheme.onPrimary : scheme.onSurface,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// Horizontal scrolling categories for phones.
class CategoryChips extends ConsumerWidget {
  const CategoryChips({super.key, required this.catalog});

  final MenuCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected =
        ref.watch(selectedCategoryProvider) ?? catalog.categories.first.id;
    final searching = ref.watch(searchQueryProvider).isNotEmpty;
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: NahumSpace.md),
        itemCount: catalog.categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: NahumSpace.sm),
        itemBuilder: (context, i) {
          final c = catalog.categories[i];
          return Center(
            child: ChoiceChip(
              label: Text(c.name),
              selected: !searching && c.id == selected,
              showCheckmark: false,
              onSelected: (_) {
                ref.read(searchQueryProvider.notifier).clear();
                ref.read(selectedCategoryProvider.notifier).select(c.id);
              },
            ),
          );
        },
      ),
    );
  }
}

/// The grid of items for the selected category or the search results.
class ItemGrid extends ConsumerWidget {
  const ItemGrid({
    super.key,
    required this.catalog,
    required this.onPick,
    this.onSoldOut,
  });

  /// Long-press an item to mark it sold out (or back on sale).
  final void Function(MenuItem item)? onSoldOut;

  final MenuCatalog catalog;
  final void Function(MenuItem item) onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(searchQueryProvider);
    final selectedId =
        ref.watch(selectedCategoryProvider) ?? catalog.categories.first.id;
    final category = catalog.categories.firstWhere((c) => c.id == selectedId);
    final items = query.isEmpty ? category.items : catalog.search(query);
    final text = Theme.of(context).textTheme;

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(NahumSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Nothing called “$query” on the menu.',
                style: text.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: NahumSpace.sm),
              Text(
                'Check the spelling, or pick a category.',
                style: text.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            NahumSpace.md,
            NahumSpace.md,
            NahumSpace.md,
            NahumSpace.sm,
          ),
          sliver: SliverToBoxAdapter(
            child: Text(
              query.isEmpty ? category.name : 'Results for “$query”',
              style: text.headlineMedium,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(NahumSpace.md),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisExtent: 112,
              crossAxisSpacing: NahumSpace.md,
              mainAxisSpacing: NahumSpace.md,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) => ItemTile(
              item: items[i],
              onTap: () => onPick(items[i]),
              onLongPress: onSoldOut == null
                  ? null
                  : () => onSoldOut!(items[i]),
            ),
          ),
        ),
      ],
    );
  }
}

/// One menu item: name, starting price, and a "Coming soon" or
/// "Sold out" note.
class ItemTile extends StatelessWidget {
  const ItemTile({
    super.key,
    required this.item,
    required this.onTap,
    this.onLongPress,
  });

  final MenuItem item;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final prices = item.variants.map((v) => v.price).toList()..sort();
    final single = prices.first == prices.last;
    final priceLabel = single
        ? prices.first.format()
        : 'from ${prices.first.format()}';

    final note = item.soldOut
        ? 'Sold out'
        : item.comingSoon
        ? 'Coming soon'
        : null;

    final tile = Pressable(
      onTap: item.canSell ? onTap : null,
      semanticLabel:
          '${item.name}, $priceLabel'
          '${note == null ? '' : ', ${note.toLowerCase()}'}',
      child: Ink(
        padding: const EdgeInsets.all(NahumSpace.md),
        decoration: BoxDecoration(
          color: item.soldOut ? scheme.surfaceContainerHighest : scheme.surface,
          borderRadius: const BorderRadius.all(NahumRadius.card),
          border: Border.all(color: scheme.outlineVariant),
          boxShadow: NahumShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                item.name,
                style: item.soldOut
                    ? text.titleMedium!.copyWith(
                        color: scheme.onSurfaceVariant,
                        decoration: TextDecoration.lineThrough,
                      )
                    : text.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Coming-soon items show the note in place of the price, so a
            // long name on a narrow tile never pushes the row out of shape.
            Text(
              note == null ? priceLabel : '$note · $priceLabel',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium!.tabular.copyWith(
                color: item.soldOut
                    ? scheme.error
                    : item.comingSoon
                    ? scheme.tertiary
                    : scheme.onSurfaceVariant,
                fontWeight: note == null ? null : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
    if (onLongPress == null) return tile;
    return GestureDetector(onLongPress: onLongPress, child: tile);
  }
}
