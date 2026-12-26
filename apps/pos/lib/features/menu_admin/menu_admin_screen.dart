import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../register/menu_provider.dart';
import 'addon_groups_screen.dart';
import 'item_editor_screen.dart';
import 'menu_import_screen.dart';
import 'menu_photo.dart';
import '../../common/format.dart';
import '../../common/problem.dart';

extension StationLabel on Station {
  String get label => switch (this) {
    Station.bar => 'Bar',
    Station.kitchen => 'Kitchen',
    Station.pastry => 'Pastry',
  };
}

/// The menu, category by category: prices, sizes, add-ons, sold out.
class MenuAdminScreen extends ConsumerWidget {
  const MenuAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(menuProvider);
    return NahumPage(
      appBar: AppBar(
        title: const Text('Menu & prices'),
        actions: [
          BarAction(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AddonGroupsScreen(),
              ),
            ),
            icon: Icons.tune,
            label: 'Add-ons',
          ),
          BarAction(
            onPressed: () => editCategory(context, ref, null),
            icon: Icons.create_new_folder_outlined,
            label: 'Add category',
          ),
          PopupMenuButton<Future<void> Function(BuildContext, WidgetRef)>(
            tooltip: 'More',
            onSelected: (run) => run(context, ref),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: saveMenuSpreadsheet,
                child: Text('Save as a spreadsheet'),
              ),
              PopupMenuItem(
                value: loadMenuSpreadsheet,
                child: Text('Load a spreadsheet'),
              ),
            ],
          ),
          const SizedBox(width: NahumSpace.sm),
        ],
      ),
      addButton: FloatingActionButton.extended(
        onPressed: () => openItemEditor(context, null),
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
      body: menu.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => LoadProblem(
          'Could not load the menu.',
          error: e,
          stack: s,
          onRetry: () => ref.invalidate(menuProvider),
        ),
        data: (catalog) => _MenuList(catalog: catalog),
      ),
    );
  }
}

void openItemEditor(BuildContext context, MenuItem? item) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => ItemEditorScreen(item: item)));

class _MenuList extends StatefulWidget {
  const _MenuList({required this.catalog});

  final MenuCatalog catalog;

  @override
  State<_MenuList> createState() => _MenuListState();
}

class _MenuListState extends State<_MenuList> {
  String _query = '';

  /// The category to show, or null for all of them.
  String? _only;

  @override
  Widget build(BuildContext context) {
    final catalog = widget.catalog;
    final query = _query.trim().toLowerCase();
    final shown = [
      for (final (i, c) in catalog.categories.indexed)
        if (_only == null || c.id == _only || query.isNotEmpty)
          (
            at: i,
            category: c,
            items: [
              for (final item in c.items)
                if (item.name.toLowerCase().contains(query)) item,
            ],
          ),
    ]..removeWhere((s) => query.isNotEmpty && s.items.isEmpty);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final soldOut = catalog.items.where((i) => i.soldOut).length;
    return Center(
      child: PaperSheet(
        maxWidth: 860,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            NahumSpace.md,
            NahumSpace.sm,
            NahumSpace.md,
            96,
          ),
          children: [
            Text(
              '${catalog.items.length} items in ${catalog.categories.length} '
              'categories${soldOut == 0 ? '' : '  ·  $soldOut sold out today'}'
              '. Tap an item to change it. Sold-out items come back on sale '
              'when the next day is opened.',
              style: text.bodyMedium!.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: NahumSpace.md),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Find an item',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            if (query.isEmpty) ...[
              const SizedBox(height: NahumSpace.sm),
              Builder(
                builder: (context) {
                  final chips = [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _only == null,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _only = null),
                    ),
                    for (final c in catalog.categories)
                      ChoiceChip(
                        label: Text(c.name),
                        selected: _only == c.id,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _only = c.id),
                      ),
                  ];
                  // On a phone, one row that scrolls: all of them would
                  // fill the screen before the first item.
                  return MediaQuery.sizeOf(context).width < 600
                      ? SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(spacing: NahumSpace.xs, children: chips),
                        )
                      : Wrap(spacing: NahumSpace.xs, children: chips);
                },
              ),
            ],
            if (shown.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: NahumSpace.lg),
                child: EmptyNote(
                  compact: true,
                  title: 'Nothing called “${_query.trim()}”',
                  body: 'Check the spelling, or add it as a new item.',
                ),
              ),
            for (final (at: i, category: c, :items) in shown) ...[
              const SizedBox(height: NahumSpace.lg),
              Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: c.name,
                        style: text.titleLarge,
                        children: [
                          TextSpan(
                            text: '  ·  ${c.station.label}',
                            style: text.bodyMedium!.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _CategoryMenu(
                    category: c,
                    first: i == 0,
                    last: i == catalog.categories.length - 1,
                  ),
                ],
              ),
              if (c.items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: NahumSpace.sm),
                  child: Text('No items yet.', style: text.bodyMedium),
                ),
              for (final item in items) _ItemRow(item: item),
            ],
          ],
        ),
      ),
    );
  }
}

class _ItemRow extends ConsumerWidget {
  const _ItemRow({required this.item});

  final MenuItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prices = [for (final v in item.variants) v.price.format()];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: item.photo == null ? null : MenuPhoto(item.photo!, size: 48),
      title: Text(item.name),
      subtitle: Text(
        [
          prices.join(' / '),
          if (item.comingSoon) 'Coming soon',
          if (item.served case final s?) 'Served ${s.label}',
          if (item.planned case final p?) 'New prices ${formatDay(p.from)}',
        ].join('  ·  '),
      ),
      onTap: () => openItemEditor(context, item),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Sold out', style: Theme.of(context).textTheme.labelMedium),
          Switch(
            value: item.soldOut,
            onChanged: (v) =>
                ref.read(menuEditorProvider).setSoldOut(item.id, v),
          ),
        ],
      ),
    );
  }
}

class _CategoryMenu extends ConsumerWidget {
  const _CategoryMenu({
    required this.category,
    required this.first,
    required this.last,
  });

  final MenuCategory category;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editor = ref.read(menuEditorProvider);
    return PopupMenuButton<String>(
      tooltip: 'More for ${category.name}',
      onSelected: (v) async {
        switch (v) {
          case 'edit':
            await editCategory(context, ref, category);
          case 'up':
            await editor.update((m) => m.moveCategory(category.id, -1));
          case 'down':
            await editor.update((m) => m.moveCategory(category.id, 1));
          case 'remove':
            try {
              await editor.update((m) => m.withoutCategory(category.id));
            } on StateError catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(e.message)));
              }
            }
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: 'edit',
          child: Text('Rename or change station'),
        ),
        if (!first) const PopupMenuItem(value: 'up', child: Text('Move up')),
        if (!last) const PopupMenuItem(value: 'down', child: Text('Move down')),
        const PopupMenuItem(value: 'remove', child: Text('Remove category')),
      ],
    );
  }
}

/// Adds a category, or renames one and changes where its items are made.
Future<void> editCategory(
  BuildContext context,
  WidgetRef ref,
  MenuCategory? category,
) async {
  final name = TextEditingController(text: category?.name);
  var station = category?.station ?? Station.bar;
  final saved = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(
          category == null ? 'Add category' : 'Edit ${category.name}',
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: name,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Category name'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: NahumSpace.md),
              Text('Made at', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: NahumSpace.xs),
              Wrap(
                spacing: NahumSpace.sm,
                children: [
                  for (final s in Station.values)
                    ChoiceChip(
                      label: Text(s.label),
                      selected: station == s,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => station = s),
                    ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: name.text.trim().isEmpty
                ? null
                : () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
  final n = name.text.trim();
  name.dispose();
  if (saved != true) return;
  await ref
      .read(menuEditorProvider)
      .update(
        (m) => m.withCategory(
          category == null
              ? MenuCategory(
                  id: slugId(n, m.categories.map((c) => c.id)),
                  name: n,
                  station: station,
                  items: const [],
                )
              : m.category(category.id)!.copyWith(name: n, station: station),
        ),
      );
}
