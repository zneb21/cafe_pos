import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../register/menu_provider.dart';

/// Add-on groups such as "Milk" or "Extra shot", and their prices.
class AddonGroupsScreen extends ConsumerWidget {
  const AddonGroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(menuProvider).value;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Add-ons')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context, null),
        icon: const Icon(Icons.add),
        label: const Text('Add group'),
      ),
      body: menu == null
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    NahumSpace.md,
                    NahumSpace.sm,
                    NahumSpace.md,
                    96,
                  ),
                  children: [
                    Text(
                      'Each group is a set of choices, like the milk or extra '
                      'shots. Turn a group on for an item in that item\'s page.',
                      style: text.bodyMedium,
                    ),
                    for (final g in menu.modifierGroups.values)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(g.name),
                        subtitle: Text(
                          [
                            _rule(g),
                            '${menu.items.where((i) => i.modifierGroupIds.contains(g.id)).length} items',
                            g.modifiers
                                .map(
                                  (m) => m.price.isZero
                                      ? m.name
                                      : '${m.name} +${m.price.format()}',
                                )
                                .join(', '),
                          ].join('  ·  '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.edit_outlined),
                        onTap: () => _edit(context, g),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  static String _rule(ModifierGroup g) => g.isRequired
      ? (g.maxSelected == 1
            ? 'Pick 1'
            : 'Pick ${g.minSelected} to ${g.maxSelected}')
      : 'Up to ${g.maxSelected}';

  Future<void> _edit(BuildContext context, ModifierGroup? group) =>
      showDialog<void>(
        context: context,
        builder: (_) => _GroupDialog(group: group),
      );
}

class _Choice {
  _Choice(this.id, String name, Money price)
    : name = TextEditingController(text: name),
      price = TextEditingController(
        text: price.isZero
            ? ''
            : '${price.centavos / 100}'.replaceAll(RegExp(r'\.0$'), ''),
      );

  final String? id;
  final TextEditingController name;
  final TextEditingController price;
}

class _GroupDialog extends ConsumerStatefulWidget {
  const _GroupDialog({this.group});

  final ModifierGroup? group;

  @override
  ConsumerState<_GroupDialog> createState() => _GroupDialogState();
}

class _GroupDialogState extends ConsumerState<_GroupDialog> {
  ModifierGroup? get _group => widget.group;
  late final _name = TextEditingController(text: _group?.name);
  late bool _required = _group?.isRequired ?? false;
  late bool _icedOnly = _group?.icedOnly ?? false;
  late int _max = _group?.maxSelected ?? 1;
  late final List<_Choice> _choices = [
    for (final m in _group?.modifiers ?? const <Modifier>[])
      _Choice(m.id, m.name, m.price),
    if (_group == null) _Choice(null, '', Money.zero),
  ];
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    for (final c in _choices) {
      c.name.dispose();
      c.price.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return setState(() => _error = 'Give the group a name.');
    final modifiers = <Modifier>[];
    final used = <String>{};
    for (final c in _choices) {
      final n = c.name.text.trim();
      if (n.isEmpty) continue;
      final price = c.price.text.trim().isEmpty
          ? Money.zero
          : parsePesos(c.price.text);
      if (price == null) {
        return setState(() => _error = 'Check the price for $n.');
      }
      final id = c.id ?? slugId(n, used);
      used.add(id);
      modifiers.add(Modifier(id: id, name: n, price: price));
    }
    if (modifiers.isEmpty) {
      return setState(() => _error = 'Add at least one choice.');
    }
    final max = _max.clamp(1, modifiers.length);
    await ref
        .read(menuEditorProvider)
        .update(
          (m) => m.withGroup(
            ModifierGroup(
              id: _group?.id ?? slugId(name, m.modifierGroups.keys),
              name: name,
              modifiers: modifiers,
              minSelected: _required ? 1 : 0,
              maxSelected: max,
              icedOnly: _icedOnly,
            ),
          ),
        );
    if (mounted) Navigator.pop(context);
  }

  Future<void> _remove() async {
    try {
      await ref
          .read(menuEditorProvider)
          .update((m) => m.withoutGroup(_group!.id));
      if (mounted) Navigator.pop(context);
    } on StateError catch (e) {
      setState(() => _error = 'Not removed. ${e.message}.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(_group == null ? 'Add group' : 'Edit ${_group!.name}'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null) ...[
                Text(
                  _error!,
                  style: text.bodyMedium!.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
                const SizedBox(height: NahumSpace.sm),
              ],
              TextField(
                controller: _name,
                autofocus: _group == null,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Group name',
                  hintText: 'e.g. Milk, Extra shot',
                  border: OutlineInputBorder(),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Must choose one'),
                value: _required,
                onChanged: (v) => setState(() => _required = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Only for cold drinks'),
                subtitle: const Text('Hidden when a hot size is chosen'),
                value: _icedOnly,
                onChanged: (v) => setState(() => _icedOnly = v),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text('Most they can pick', style: text.bodyLarge),
                  ),
                  IconButton.outlined(
                    tooltip: 'Fewer',
                    onPressed: _max > 1 ? () => setState(() => _max--) : null,
                    icon: const Icon(Icons.remove),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      '$_max',
                      textAlign: TextAlign.center,
                      style: text.titleLarge,
                    ),
                  ),
                  IconButton.outlined(
                    tooltip: 'More',
                    onPressed: () => setState(() => _max++),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: NahumSpace.md),
              Text('Choices', style: text.titleMedium),
              for (final (i, c) in _choices.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: NahumSpace.sm),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: c.name,
                          decoration: InputDecoration(
                            labelText: 'Choice ${i + 1}',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: NahumSpace.sm),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: c.price,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Extra',
                            hintText: 'Free',
                            prefixText: '+₱ ',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(
                    () => _choices.add(_Choice(null, '', Money.zero)),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Add a choice'),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (_group != null)
          TextButton(onPressed: _remove, child: const Text('Remove group')),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
