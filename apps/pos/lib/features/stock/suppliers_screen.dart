import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/ids.dart';
import 'stock_providers.dart';

/// Who the café buys from and how to reach them.
class SuppliersScreen extends ConsumerWidget {
  const SuppliersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(suppliersProvider).value ?? const <Supplier>[];
    return Scaffold(
      appBar: AppBar(title: const Text('Suppliers')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => editSupplier(context, null),
        icon: const Icon(Icons.add),
        label: const Text('Add supplier'),
      ),
      body: list.isEmpty
          ? const EmptyNote(
              title: 'No suppliers yet',
              body: 'Add who you buy from to group the shopping list.',
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    NahumSpace.md,
                    0,
                    NahumSpace.md,
                    96,
                  ),
                  children: [
                    for (final s in list)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(s.name),
                        subtitle: s.contact.isEmpty ? null : Text(s.contact),
                        onTap: () => editSupplier(context, s),
                        trailing: IconButton(
                          tooltip: 'Remove ${s.name}',
                          onPressed: () => _remove(context, ref, s),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, Supplier s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${s.name}?'),
        content: const Text('Past deliveries keep the name.'),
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
    if (ok == true) await ref.read(stockActionsProvider).removeSupplier(s);
  }
}

/// Adds or changes a supplier. Returns it, or null when cancelled.
Future<Supplier?> editSupplier(BuildContext context, Supplier? supplier) =>
    showDialog<Supplier>(
      context: context,
      builder: (_) => _SupplierDialog(supplier: supplier),
    );

class _SupplierDialog extends ConsumerStatefulWidget {
  const _SupplierDialog({this.supplier});

  final Supplier? supplier;

  @override
  ConsumerState<_SupplierDialog> createState() => _SupplierDialogState();
}

class _SupplierDialogState extends ConsumerState<_SupplierDialog> {
  late final _name = TextEditingController(text: widget.supplier?.name);
  late final _contact = TextEditingController(text: widget.supplier?.contact);

  @override
  void dispose() {
    _name.dispose();
    _contact.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final s = Supplier(
      id: widget.supplier?.id ?? newId(),
      name: _name.text.trim(),
      contact: _contact.text.trim(),
    );
    await ref.read(stockActionsProvider).saveSupplier(s);
    if (mounted) Navigator.pop(context, s);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.supplier == null ? 'Add supplier' : 'Edit supplier'),
    content: SizedBox(
      width: 420,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: NahumSpace.sm),
            TextField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: NahumSpace.md),
            TextField(
              controller: _contact,
              decoration: const InputDecoration(
                labelText: 'Phone or how to order (optional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _name.text.trim().isEmpty ? null : _save,
        child: const Text('Save'),
      ),
    ],
  );
}
