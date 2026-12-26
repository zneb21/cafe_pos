import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../register/menu_provider.dart';
import '../../common/forms.dart';
import '../../data/problem_log.dart';
import '../../data/providers.dart';
import '../customers/settle.dart';
import '../day/day_providers.dart';
import 'menu_photo.dart';
import 'planned_prices.dart';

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
  late Set<Allergen>? _contains = _item?.allergens;
  late ServedHours? _served = _item?.served;
  late PlannedPrices? _planned = _item?.planned;
  late String? _photo = _item?.photo;
  Uint8List? _newPhoto;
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
    final photos = ref.read(photoStoreProvider);
    final before = _item?.photo;
    String? fresh;
    try {
      if (_newPhoto case final bytes?) {
        fresh = _photo = await photos.save('menu', bytes);
      }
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
                photo: _photo,
                allergens: _contains,
                served: _served,
                planned: _planned,
              ),
            ),
          );
      if (before != null && before != _photo) await photos.delete(before);
      if (mounted) Navigator.pop(context);
    } catch (e, s) {
      ProblemLog.add(e, s);
      // The menu still has the old picture, so the new one is not needed.
      if (fresh != null) {
        _photo = before;
        await photos.delete(fresh);
      }
      if (mounted) setState(() => _error = 'Not saved. Try again.');
    }
  }

  Future<void> _takePhoto() async {
    try {
      final bytes = await ref.read(receiptCameraProvider).take(maxSide: 640);
      if (bytes != null && mounted) setState(() => _newPhoto = bytes);
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (mounted) tryAgain(context, 'The picture could not be added');
    }
  }

  Future<void> _plan() async {
    final plan = await planPrices(
      context,
      item: _item!.copyWith(planned: () => _planned),
      today: ref.read(businessTodayProvider),
    );
    if (plan != null) setState(() => _planned = plan);
  }

  Future<void> _pickTime({required bool start}) async {
    final s = _served!;
    final now = start ? s.from : s.to;
    final t = await showTimePicker(
      context: context,
      helpText: start ? 'Served from' : 'Served until',
      initialTime: TimeOfDay(hour: now ~/ 60, minute: now % 60),
    );
    if (t == null) return;
    final m = t.hour * 60 + t.minute;
    setState(
      () => _served = ServedHours(
        from: start ? m : s.from,
        to: start ? s.to : m,
        days: s.days,
      ),
    );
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
    if (_item?.photo case final photo?) {
      await ref.read(photoStoreProvider).delete(photo);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final menu = ref.watch(menuProvider).value;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    if (menu == null) {
      return const NahumPage(body: Center(child: CircularProgressIndicator()));
    }
    const gap = SizedBox(height: NahumSpace.lg);
    return KeepTyping(
      child: NahumPage(
        appBar: AppBar(
          title: Text(_item == null ? 'Add item' : 'Edit ${_item!.name}'),
          actions: [
            if (_item != null)
              IconButton(
                tooltip: 'Remove item',
                onPressed: _remove,
                icon: const Icon(Icons.delete_outline),
              ),
            BarSave(onPressed: _save),
          ],
        ),
        body: Center(
          child: PaperSheet(
            maxWidth: 760,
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
                  decoration: const InputDecoration(labelText: 'Item name'),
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
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove size ${i + 1}',
                          onPressed: _sizes.length == 1
                              ? null
                              : () => setState(
                                  () => _sizes.removeAt(i).dispose(),
                                ),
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
                if (_item case final item?)
                  if (_planned case final plan?)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.event_outlined),
                      title: Text('From ${formatDay(plan.from)}'),
                      subtitle: Text(plannedWords(item, plan)),
                      onTap: _plan,
                      trailing: IconButton(
                        tooltip: 'Drop the new prices',
                        onPressed: () => setState(() => _planned = null),
                        icon: const Icon(Icons.close),
                      ),
                    )
                  else
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _plan,
                        icon: const Icon(Icons.event_outlined),
                        label: const Text('Set new prices for later'),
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
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Only at some hours'),
                  subtitle: Text(_served?.label ?? 'Served all day'),
                  value: _served != null,
                  onChanged: (on) => setState(
                    () => _served = on
                        ? _item?.served ??
                              const ServedHours(from: 6 * 60, to: 11 * 60)
                        : null,
                  ),
                ),
                if (_served case final served?) ...[
                  Wrap(
                    spacing: NahumSpace.sm,
                    runSpacing: NahumSpace.sm,
                    children: [
                      OutlinedButton(
                        onPressed: () => _pickTime(start: true),
                        child: const Text('Change start'),
                      ),
                      OutlinedButton(
                        onPressed: () => _pickTime(start: false),
                        child: const Text('Change end'),
                      ),
                    ],
                  ),
                  const SizedBox(height: NahumSpace.sm),
                  Wrap(
                    spacing: NahumSpace.xs,
                    runSpacing: NahumSpace.xs,
                    children: [
                      for (var d = 1; d <= 7; d++)
                        FilterChip(
                          label: Text(weekdayNames[d - 1].substring(0, 3)),
                          showCheckmark: false,
                          // None chosen means every day.
                          selected:
                              served.days.isEmpty || served.days.contains(d),
                          onSelected: (on) {
                            final all = {1, 2, 3, 4, 5, 6, 7};
                            final days = served.days.isEmpty
                                ? all
                                : {...served.days};
                            on ? days.add(d) : days.remove(d);
                            if (days.isEmpty) return;
                            setState(
                              () => _served = ServedHours(
                                from: served.from,
                                to: served.to,
                                days: days.length == 7 ? const {} : days,
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ],
                gap,
                Text('Contains', style: text.titleMedium),
                const SizedBox(height: NahumSpace.xs),
                Text(
                  'Shown when choosing the item, and checked against a '
                  "regular's allergies.",
                  style: text.bodyMedium!.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: NahumSpace.sm),
                Wrap(
                  spacing: NahumSpace.sm,
                  runSpacing: NahumSpace.sm,
                  children: [
                    for (final a in Allergen.values)
                      FilterChip(
                        label: Text(a.label),
                        selected: _contains?.contains(a) ?? false,
                        onSelected: (on) => setState(() {
                          final now = {...?_contains};
                          on ? now.add(a) : now.remove(a);
                          // Taking the last one off does not mean "none".
                          _contains = now.isEmpty ? null : now;
                        }),
                      ),
                    FilterChip(
                      label: const Text('None of these'),
                      selected: _contains != null && _contains!.isEmpty,
                      onSelected: (on) =>
                          setState(() => _contains = on ? const {} : null),
                    ),
                  ],
                ),
                gap,
                Text('Picture', style: text.titleMedium),
                const SizedBox(height: NahumSpace.sm),
                Wrap(
                  spacing: NahumSpace.md,
                  runSpacing: NahumSpace.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (_newPhoto case final bytes?)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          bytes,
                          width: 96,
                          height: 96,
                          fit: BoxFit.cover,
                          semanticLabel: 'The new picture',
                          errorBuilder: (_, _, _) =>
                              const SizedBox.square(dimension: 96),
                        ),
                      )
                    else if (_photo case final name?)
                      MenuPhoto(name, size: 96),
                    OutlinedButton.icon(
                      onPressed: _takePhoto,
                      icon: Icon(
                        ref.watch(receiptCameraProvider).usesCamera
                            ? Icons.photo_camera_outlined
                            : Icons.image_outlined,
                      ),
                      label: Text(
                        _newPhoto == null && _photo == null
                            ? 'Add a picture'
                            : 'Change the picture',
                      ),
                    ),
                    if (_newPhoto != null || _photo != null)
                      TextButton(
                        onPressed: () => setState(() {
                          _newPhoto = null;
                          _photo = null;
                        }),
                        child: const Text('Take it off'),
                      ),
                  ],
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
                    const DropdownMenuEntry(
                      value: null,
                      label: 'No suggestion',
                    ),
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
      ),
    );
  }
}
