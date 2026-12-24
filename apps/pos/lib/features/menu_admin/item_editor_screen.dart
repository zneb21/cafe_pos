import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../register/menu_provider.dart';
import '../../data/problem_log.dart';

/// One size and its price, being edited.
class _SizeRow {
  _SizeRow(this.id, String name, Money? price)
    : name = TextEditingController(text: name),
      price = TextEditingController(
        text: price == null ? '' : _pesosText(price),
      );

  final String? id;
  final TextEditingController name;
  final TextEditingController price;

  void dispose() {
    name.dispose();
    price.dispose();
  }
}

String _pesosText(Money m) => m.centavos % 100 == 0
    ? '${m.centavos ~/ 100}'
    : (m.centavos / 100).toStringAsFixed(2);

/// Adds or changes one menu item: name, category, sizes and prices,
/// add-ons, availability and a suggestion to offer with it.
class ItemEditorScreen extends ConsumerStatefulWidget {
  const ItemEditorScreen({super.key, this.item});

  final MenuItem? item;

  @override
  ConsumerState<ItemEditorScreen> createState() => _ItemEditorScreenState();
}

class _ItemEditorScreenState extends ConsumerState<ItemEditorScreen> {
  MenuItem? get _item => widget.item;
  late final _name = TextEditingController(text: _item?.name);
  late final List<_SizeRow> _sizes = [
    for (final v in _item?.variants ?? const <Variant>[])
      _SizeRow(v.id, v.name, v.price),
    if (_item == null) _SizeRow(null, 'Regular', null),
  ];
  late String? _categoryId = _item?.categoryId;
  late final Set<String> _groups = {...?_item?.modifierGroupIds};
  late bool _comingSoon = _item?.comingSoon ?? false;
  late bool _soldOut = _item?.soldOut ?? false;
  late String? _upsell = _item?.upsellItemId;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    for (final s in _sizes) {
      s.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return setState(() => _error = 'Give the item a name.');
    if (_categoryId == null) {
      return setState(() => _error = 'Choose a category.');
    }
    final variants = <Variant>[];
    final usedIds = <String>{};
    for (final s in _sizes) {
      final price = parsePesos(s.price.text);
      final sizeName = s.name.text.trim();
      if (sizeName.isEmpty || price == null) {
        return setState(
          () => _error = 'Every size needs a name and a price in pesos.',
        );
      }
      final id = s.id ?? slugId(sizeName, usedIds);
      usedIds.add(id);
      variants.add(Variant(id: id, name: sizeName, price: price));
    }
    if (variants.isEmpty) {
      return setState(() => _error = 'Add at least one size and price.');
    }
    try {
      await ref
          .read(menuEditorProvider)
          .update(
            (m) => m.withItem(
              MenuItem(
                id: _item?.id ?? slugId(name, m.items.map((i) => i.id)),
                name: name,
                categoryId: _categoryId!,
                variants: variants,
                // Keep the menu's order of add-on groups.
                modifierGroupIds: [
                  for (final id in m.modifierGroups.keys)
                    if (_groups.contains(id)) id,
                ],
                comingSoon: _comingSoon,
                soldOut: _soldOut,
                favourite: _item?.favourite ?? false,
                upsellItemId: _upsell == _item?.id ? null : _upsell,
              ),
            ),
          );
      if (mounted) Navigator.pop(context);
    } catch (e, s) {
      ProblemLog.add(e, s);
      setState(() => _error = 'Not saved.');
    }
  }

  Future<void> _remove() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${_item!.name}?'),
        content: const Text(
          'It leaves the menu. Past orders keep it as it was sold.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(menuEditorProvider).update((m) => m.withoutItem(_item!.id));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final menu = ref.watch(menuProvider).value;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    if (menu == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    const gap = SizedBox(height: NahumSpace.lg);
    return Scaffold(
      appBar: AppBar(
        title: Text(_item == null ? 'Add item' : 'Edit ${_item!.name}'),
        actions: [
          if (_item != null)
            IconButton(
              tooltip: 'Remove item',
              onPressed: _remove,
              icon: const Icon(Icons.delete_outline),
            ),
          Padding(
            padding: const EdgeInsets.only(right: NahumSpace.md),
            child: FilledButton(onPressed: _save, child: const Text('Save')),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(NahumSpace.md),
            children: [
              if (_error != null) ...[
                Text(
                  _error!,
                  style: text.bodyLarge!.copyWith(color: scheme.error),
                ),
                const SizedBox(height: NahumSpace.md),
              ],
              TextField(
                controller: _name,
                autofocus: _item == null,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Item name',
                  border: OutlineInputBorder(),
                ),
              ),
              gap,
              Text('Category', style: text.titleMedium),
              const SizedBox(height: NahumSpace.sm),
              Wrap(
                spacing: NahumSpace.sm,
                runSpacing: NahumSpace.sm,
                children: [
                  for (final c in menu.categories)
                    ChoiceChip(
                      label: Text(c.name),
                      selected: _categoryId == c.id,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _categoryId = c.id),
                    ),
                ],
              ),
              gap,
              Text('Sizes and prices', style: text.titleMedium),
              for (final (i, s) in _sizes.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: NahumSpace.sm),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: s.name,
                          decoration: InputDecoration(
                            labelText: 'Size ${i + 1}',
                            hintText: 'e.g. Iced 16oz',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: NahumSpace.sm),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: s.price,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          decoration: InputDecoration(
                            labelText: 'Price ${i + 1}',
                            prefixText: '₱ ',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove size ${i + 1}',
                        onPressed: _sizes.length == 1
                            ? null
                            : () =>
                                  setState(() => _sizes.removeAt(i).dispose()),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () =>
                      setState(() => _sizes.add(_SizeRow(null, '', null))),
                  icon: const Icon(Icons.add),
                  label: const Text('Add a size'),
                ),
              ),
              gap,
              Text('Add-ons offered', style: text.titleMedium),
              const SizedBox(height: NahumSpace.sm),
              if (menu.modifierGroups.isEmpty)
                Text('No add-on groups yet.', style: text.bodyMedium),
              Wrap(
                spacing: NahumSpace.sm,
                runSpacing: NahumSpace.sm,
                children: [
                  for (final g in menu.modifierGroups.values)
                    FilterChip(
                      label: Text(g.name),
                      selected: _groups.contains(g.id),
                      onSelected: (on) => setState(
                        () => on ? _groups.add(g.id) : _groups.remove(g.id),
                      ),
                    ),
                ],
              ),
              gap,
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Sold out today'),
                subtitle: const Text(
                  'Comes back on sale when the next day opens.',
                ),
                value: _soldOut,
                onChanged: (v) => setState(() => _soldOut = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Coming soon'),
                subtitle: const Text('Shown on the menu but not sold yet.'),
                value: _comingSoon,
                onChanged: (v) => setState(() => _comingSoon = v),
              ),
              gap,
              Text('Suggest with it', style: text.titleMedium),
              const SizedBox(height: NahumSpace.xs),
              Text(
                'When this is added, the register offers one more item, '
                'e.g. a biscuit with coffee. It never gets in the way.',
                style: text.bodyMedium!.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: NahumSpace.sm),
              DropdownMenu<String?>(
                initialSelection: _upsell,
                expandedInsets: EdgeInsets.zero,
                label: const Text('Suggested item'),
                enableFilter: true,
                requestFocusOnTap: true,
                onSelected: (v) => setState(() => _upsell = v),
                dropdownMenuEntries: [
                  const DropdownMenuEntry(value: null, label: 'No suggestion'),
                  for (final i in menu.items)
                    if (i.id != _item?.id)
                      DropdownMenuEntry(value: i.id, label: i.name),
                ],
              ),
              const SizedBox(height: 96),
            ],
          ),
        ),
      ),
    );
  }
}
