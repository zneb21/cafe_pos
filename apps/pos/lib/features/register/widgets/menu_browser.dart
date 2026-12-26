import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../cart.dart';
import '../menu_provider.dart';
import '../quick_picks.dart';

/// The page the board shows: what was tapped, else Quick picks when there
/// are any, else the first category.
String _shownPage(WidgetRef ref, MenuCatalog catalog) {
  final chosen = ref.watch(selectedCategoryProvider);
  final hasPicks = !quickPicks(ref, catalog).isEmpty;
  if (chosen == null || (chosen == QuickPicks.id && !hasPicks)) {
    return hasPicks ? QuickPicks.id : catalog.categories.first.id;
  }
  return catalog.category(chosen)?.id ??
      (hasPicks ? QuickPicks.id : catalog.categories.first.id);
}

List<({String id, String name})> _pages(WidgetRef ref, MenuCatalog catalog) => [
  if (!quickPicks(ref, catalog).isEmpty)
    (id: QuickPicks.id, name: 'Quick picks'),
  for (final c in catalog.categories) (id: c.id, name: c.name),
];

void _show(WidgetRef ref, String id) {
  ref.read(searchQueryProvider.notifier).clear();
  ref.read(selectedCategoryProvider.notifier).select(id);
}

/// The categories down the side, for wide screens.
class CategoryRail extends ConsumerWidget {
  const CategoryRail({super.key, required this.catalog, this.narrow = false});

  final MenuCatalog catalog;

  /// Beside the queue: smaller words on two lines.
  final bool narrow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = _shownPage(ref, catalog);
    final searching = ref.watch(searchQueryProvider).isNotEmpty;
    final theme = Theme.of(context);
    final pages = _pages(ref, catalog);
    return LayoutBuilder(
      builder: (context, box) {
        // A little closer together when that brings them all into view.
        final each = (box.maxHeight - 2 * NahumSpace.sm) / pages.length - 3;
        return ListView(
          padding: const EdgeInsets.all(NahumSpace.sm),
          children: [
            for (final p in pages)
              Pressable(
                onTap: () => _show(ref, p.id),
                semanticLabel: p.name,
                selected: !searching && p.id == shown,
                borderRadius: const BorderRadius.all(NahumRadius.small),
                child: Container(
                  constraints: BoxConstraints(
                    minHeight: each.clamp(44.0, NahumTargets.min),
                  ),
                  alignment: Alignment.centerLeft,
                  margin: const EdgeInsets.only(bottom: 3),
                  padding: EdgeInsets.symmetric(
                    horizontal: narrow ? NahumSpace.sm : 12,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: !searching && p.id == shown
                        ? theme.colorScheme.primary
                        : NahumLook.of(context).board,
                    borderRadius: const BorderRadius.all(NahumRadius.small),
                  ),
                  child: Text(
                    p.name,
                    style: theme.textTheme.labelLarge!.copyWith(
                      fontSize: narrow ? 13 : 15,
                      height: 1.2,
                      color: !searching && p.id == shown
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The categories above the board: in one row that scrolls on phones, all
/// in view on tablets.
class CategoryChips extends ConsumerWidget {
  const CategoryChips({super.key, required this.catalog, this.wrap = false});

  final MenuCatalog catalog;
  final bool wrap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = _shownPage(ref, catalog);
    final searching = ref.watch(searchQueryProvider).isNotEmpty;
    final pages = _pages(ref, catalog);
    Widget chip(({String id, String name}) p) => ChoiceChip(
      label: Text(p.name),
      labelStyle: wrap
          ? Theme.of(context).chipTheme.labelStyle!.copyWith(fontSize: 14)
          : null,
      padding: wrap ? const EdgeInsets.symmetric(horizontal: 6) : null,
      selected: !searching && p.id == shown,
      showCheckmark: false,
      onSelected: (_) => _show(ref, p.id),
    );
    if (wrap) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: NahumSpace.md),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Wrap(
            spacing: NahumSpace.xs,
            children: [for (final p in pages) chip(p)],
          ),
        ),
      );
    }
    return SizedBox(
      height: 52 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: NahumSpace.sm),
        itemCount: pages.length,
        separatorBuilder: (_, _) => const SizedBox(width: NahumSpace.xs),
        itemBuilder: (context, i) => Center(child: chip(pages[i])),
      ),
    );
  }
}

/// One page of the menu board: the shown category, or search results.
///
/// Prices are the buttons. Tapping one adds that size at once; tapping the
/// name opens the item to change it first.
class MenuPage extends ConsumerWidget {
  const MenuPage({
    super.key,
    required this.catalog,
    required this.onAdd,
    required this.onCustomize,
    required this.onOptions,
  });

  final MenuCatalog catalog;
  final void Function(MenuItem item, Variant variant) onAdd;
  final void Function(MenuItem item) onCustomize;

  /// Long press or right click: sold out, favourite.
  final void Function(MenuItem item) onOptions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(searchQueryProvider);
    final shown = _shownPage(ref, catalog);
    final picks = quickPicks(ref, catalog);

    final sections = <(String, List<MenuItem>)>[
      if (query.isNotEmpty)
        ('Results for “$query”', catalog.search(query))
      else if (shown == QuickPicks.id) ...[
        if (picks.favourites.isNotEmpty) ('Favourites', picks.favourites),
        if (picks.popular.isNotEmpty) ('Popular now', picks.popular),
      ] else
        (catalog.category(shown)!.name, catalog.category(shown)!.items),
    ];

    if (sections.every((s) => s.$2.isEmpty)) {
      return MenuBoard(
        child: EmptyNote(
          title: query.isEmpty
              ? 'Nothing here yet'
              : 'Nothing called “$query” on the menu.',
          body: query.isEmpty
              ? 'Add items under Menu.'
              : 'Check the spelling, or pick a category.',
        ),
      );
    }

    return MenuBoard(
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 560;
          final cell = wide ? 84.0 : 51.0;
          return ListView(
            key: PageStorageKey('$shown$query'),
            padding: EdgeInsets.fromLTRB(
              wide ? NahumSpace.lg : 12,
              NahumSpace.md,
              wide ? NahumSpace.lg : 12,
              NahumSpace.md,
            ),
            children: [
              for (final (i, (name, items)) in sections.indexed) ...[
                if (i > 0) const SizedBox(height: NahumSpace.lg),
                _Section(
                  title: name,
                  items: items,
                  cell: cell,
                  // Items from different categories share no size columns.
                  mixed: query.isNotEmpty || shown == QuickPicks.id,
                  page: this,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// The sizes the items come in, one column each: iced before hot, big
/// before small. Null when they don't fit in columns.
List<String>? sizeColumns(List<MenuItem> items, {int most = 4}) {
  final names = <String>[];
  for (final v in items.expand((i) => i.variants)) {
    if (!names.contains(v.name)) names.add(v.name);
  }
  if (names.length > most) return null;
  if (names.length < 2) return const [];
  String kind(String n) => n.split(' ').first;
  int size(String n) =>
      int.tryParse(RegExp(r'(\d+)').firstMatch(n)?.group(1) ?? '') ?? 0;
  final kinds = <String>[];
  for (final n in names) {
    if (!kinds.contains(kind(n))) kinds.add(kind(n));
  }
  final seen = [...names];
  return names..sort((a, b) {
    final byKind = kinds.indexOf(kind(a)) - kinds.indexOf(kind(b));
    if (byKind != 0) return byKind;
    final bySize = size(b) - size(a);
    return bySize != 0 ? bySize : seen.indexOf(a) - seen.indexOf(b);
  });
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.items,
    required this.cell,
    required this.mixed,
    required this.page,
  });

  final String title;
  final List<MenuItem> items;
  final double cell;
  final bool mixed;
  final MenuPage page;

  @override
  Widget build(BuildContext context) {
    final look = NahumLook.of(context);
    final columns = mixed ? null : sizeColumns(items);
    final head = Theme.of(context).textTheme.labelSmall!.copyWith(
      color: look.boardInk,
      fontWeight: FontWeight.w600,
      fontSize: 12,
      height: 1.2,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Semantics(
            header: true,
            child: BoardSign(title, size: cell > 60 ? 24 : 20),
          ),
        ),
        const SizedBox(height: NahumSpace.sm),
        if (columns != null && columns.isNotEmpty)
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                for (final c in columns)
                  SizedBox(
                    width: cell,
                    child: Text(
                      c.replaceFirst(' ', '\n'),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: head,
                    ),
                  ),
              ],
            ),
          ),
        for (final item in items)
          _ItemRow(
            key: ValueKey(item.id),
            item: item,
            columns: columns,
            cell: cell,
            page: page,
          ),
      ],
    );
  }
}

/// One line of the menu: the name, a dotted leader and its prices.
class _ItemRow extends StatelessWidget {
  const _ItemRow({
    super.key,
    required this.item,
    required this.columns,
    required this.cell,
    required this.page,
  });

  final MenuItem item;

  /// The shared size columns; empty for one price; null to name the size on
  /// each price instead.
  final List<String>? columns;
  final double cell;
  final MenuPage page;

  @override
  Widget build(BuildContext context) {
    final look = NahumLook.of(context);
    final text = Theme.of(context).textTheme;
    final note = item.comingSoon
        ? 'Coming soon'
        : item.canSell
        ? null
        : item.notNow != null &&
              !item.soldOut &&
              !item.variants.every((v) => v.soldOut)
        ? item.notNow
        : 'Sold out';
    final wide = cell > 60;
    final style = text.titleMedium!.copyWith(
      fontSize: wide ? 18 : null,
      color: item.canSell
          ? look.boardInk
          : look.boardInk.withValues(alpha: 0.7),
      height: 1.25,
      decoration: note == 'Sold out' ? TextDecoration.lineThrough : null,
    );

    final prices = <Widget>[
      if (note != null)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: NahumSpace.sm),
          child: Text(
            note,
            style: text.bodyMedium!.copyWith(
              color: look.boardInk,
              fontStyle: FontStyle.italic,
            ),
          ),
        )
      else if (columns == null || columns!.isEmpty)
        for (final v in item.variants)
          _Price(
            item: item,
            variant: v,
            width: columns == null && item.variants.length > 1
                ? cell + 4
                : cell,
            named: item.variants.length > 1,
            onTap: () => page.onAdd(item, v),
          )
      else
        for (final c in columns!)
          if (item.variants.where((v) => v.name == c).firstOrNull case final v?)
            _Price(
              item: item,
              variant: v,
              width: cell,
              named: false,
              onTap: () => page.onAdd(item, v),
            )
          else
            SizedBox(width: cell),
    ];

    return GestureDetector(
      // The name carries this for screen readers.
      excludeFromSemantics: true,
      onLongPress: () => page.onOptions(item),
      onSecondaryTap: () => page.onOptions(item),
      child: Row(
        children: [
          Expanded(
            child: Pressable(
              onTap: item.canSell ? () => page.onCustomize(item) : null,
              onLongPress: () => page.onOptions(item),
              dimmed: false,
              semanticLabel: [
                item.name,
                ?note?.toLowerCase(),
                if (item.canSell) 'choose options',
              ].join(', '),
              borderRadius: const BorderRadius.all(NahumRadius.small),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: NahumTargets.register,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: SizedBox(
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _Leader(
                        text: item.name,
                        style: style,
                        scaler: MediaQuery.textScalerOf(context),
                        color: look.dots,
                      ),
                      child: Text(
                        item.name,
                        style: style,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          ...prices,
        ],
      ),
    );
  }
}

/// A price that adds that size when tapped. A small count shows how many
/// are already on the order.
class _Price extends ConsumerWidget {
  const _Price({
    required this.item,
    required this.variant,
    required this.width,
    required this.named,
    required this.onTap,
  });

  final MenuItem item;
  final Variant variant;
  final double width;
  final bool named;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = NahumLook.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final count = ref.watch(
      cartProvider.select(
        (c) => c.lines
            .where((l) => l.item.id == item.id && l.variant.id == variant.id)
            .fold(0, (n, l) => n + l.quantity),
      ),
    );
    return SizedBox(
      width: width,
      child: Pressable(
        onTap: variant.soldOut ? null : onTap,
        semanticLabel: [
          '${variant.soldOut ? 'Sold out:' : 'Add'} ${item.name}',
          if (item.variants.length > 1) variant.name,
          variant.price.format(),
          if (count > 0) '$count on the order',
        ].join(', '),
        borderRadius: const BorderRadius.all(NahumRadius.small),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                constraints: BoxConstraints(minHeight: width > 60 ? 52 : 48),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: look.price,
                  borderRadius: const BorderRadius.all(NahumRadius.small),
                  border: Border.all(
                    color: count > 0 ? look.priceInk : scheme.outline,
                    width: count > 0 ? 2 : 1,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (named)
                      Text(
                        variant.name,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelSmall!.copyWith(
                          color: look.boardInk,
                          fontSize: 11,
                          height: 1.1,
                        ),
                      ),
                    FittedBox(
                      child: Text(
                        variant.soldOut ? 'Out' : variant.price.formatShort(),
                        style: text.titleMedium!.tabular.copyWith(
                          fontSize: width > 60 ? 18 : null,
                          color: look.priceInk,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (count > 0)
                Positioned(
                  right: -3,
                  top: -5,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 21,
                      minHeight: 21,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: const BorderRadius.all(NahumRadius.pill),
                    ),
                    child: Text(
                      '$count',
                      style: text.labelSmall!.tabular.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        height: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dots from the end of the name to the prices.
class _Leader extends CustomPainter {
  _Leader({
    required this.text,
    required this.style,
    required this.scaler,
    required this.color,
  });

  final String text;
  final TextStyle style;
  final TextScaler scaler;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 3,
    )..layout(maxWidth: size.width);
    final last = painter.computeLineMetrics().last;
    final paint = Paint()..color = color;
    for (var x = last.width + 10; x < size.width - 6; x += 5) {
      canvas.drawCircle(Offset(x, last.baseline - 1), 0.9, paint);
    }
    painter.dispose();
  }

  @override
  bool shouldRepaint(_Leader old) =>
      old.text != text ||
      old.style != style ||
      old.color != color ||
      old.scaler != scaler;
}
