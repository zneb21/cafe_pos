import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import 'customer_editor.dart';
import 'customer_providers.dart';

/// Who an order is for: a name to call out, or one of the regulars. An
/// empty name takes the name off.
typedef WhoFor = ({String name, Customer? customer});

/// Asks who the order is for. Null if cancelled.
Future<WhoFor?> askWhoFor(
  BuildContext context, {
  String initial = '',
  String title = 'Name for the order',
  String label = 'Name to call out',
}) => showDialog<WhoFor>(
  context: context,
  builder: (_) => _WhoForDialog(initial: initial, title: title, label: label),
);

/// Regulars whose name or number matches [query], people whose name starts
/// with it first.
List<CustomerCard> findCustomers(List<CustomerCard> all, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return all;
  final digits = q.replaceAll(RegExp(r'\D'), '');
  bool starts(CustomerCard c) => c.customer.name.toLowerCase().startsWith(q);
  final found = [
    for (final c in all)
      if (c.customer.name.toLowerCase().contains(q) ||
          (digits.length >= 3 &&
              (c.customer.phone ?? '')
                  .replaceAll(RegExp(r'\D'), '')
                  .contains(digits)))
        c,
  ];
  return [...found.where(starts), ...found.where((c) => !starts(c))];
}

class _WhoForDialog extends ConsumerStatefulWidget {
  const _WhoForDialog({
    required this.initial,
    required this.title,
    required this.label,
  });

  final String initial;
  final String title;
  final String label;

  @override
  ConsumerState<_WhoForDialog> createState() => _WhoForDialogState();
}

class _WhoForDialogState extends ConsumerState<_WhoForDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _use(String name, [Customer? customer]) =>
      Navigator.pop(context, (name: name, customer: customer));

  Future<void> _addRegular() async {
    final added = await Navigator.of(context).push(
      MaterialPageRoute<Customer>(
        builder: (_) => CustomerEditor(name: _name.text.trim()),
      ),
    );
    if (added != null && mounted) _use(added.name, added);
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(customersProvider).value ?? const [];
    final typed = _name.text.trim();
    final found = typed.isEmpty
        ? const <CustomerCard>[]
        : findCustomers(all, typed).take(4).toList();
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: widget.label,
                  helperText: all.isEmpty
                      ? null
                      : 'A name or phone number finds a regular',
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (v) => _use(v),
              ),
              for (final c in found)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.local_cafe_outlined),
                  title: Text(c.customer.name),
                  subtitle: Text(
                    [
                      ?c.customer.phone,
                      c.visits == 1 ? '1 order' : '${c.visits} orders',
                    ].join('  ·  '),
                  ),
                  onTap: () => _use(c.customer.name, c.customer),
                ),
              const SizedBox(height: NahumSpace.sm),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _addRegular,
                  icon: const Icon(Icons.person_add_alt),
                  label: const Text('Save as a regular'),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (widget.initial.isNotEmpty)
          TextButton(onPressed: () => _use(''), child: const Text('Remove')),
        FilledButton(
          onPressed: () => _use(_name.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
