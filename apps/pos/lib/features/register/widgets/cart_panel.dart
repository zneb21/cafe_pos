import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../cart.dart';
import '../checkout.dart';
import '../../tables/table_providers.dart';
import 'discount_sheet.dart';

/// The current order: lines, total and the one main action, Pay.
class CartPanel extends ConsumerWidget {
  const CartPanel({
    super.key,
    required this.onPay,
    required this.onPayLater,
    required this.onSplit,
  });

  final VoidCallback onPay;

  /// Saves the order and opens it to be paid part by part.
  final VoidCallback onSplit;

  /// Saves the order under the customer's name, unpaid.
  final VoidCallback onPayLater;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final number = ref.watch(nextOrderNumberProvider).value;
    final tableName = cart.tableId == null
        ? null
        : (ref.watch(tableStatusesProvider).value ?? const [])
                  .where((s) => s.table.id == cart.tableId)
                  .firstOrNull
                  ?.table
                  .name ??
              'Table';
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            NahumSpace.lg,
            NahumSpace.lg,
            NahumSpace.lg,
            NahumSpace.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      cart.editing != null
                          ? 'Adding to #${cart.editing!.number}'
                          : number == null
                          ? 'New order'
                          : 'Order #$number',
                      style: text.headlineMedium,
                    ),
                  ),
                  if (!cart.isEmpty || cart.editing != null)
                    TextButton(
                      onPressed: () => _clearWithUndo(context, ref),
                      child: Text(cart.editing != null ? 'Stop' : 'Clear'),
                    ),
                ],
              ),
              Row(
                children: [
                  if (tableName != null)
                    Padding(
                      padding: const EdgeInsets.only(right: NahumSpace.sm),
                      child: Chip(
                        avatar: const Icon(Icons.table_restaurant_outlined),
                        label: Text(tableName),
                      ),
                    ),
                  Flexible(
                    child: TextButton.icon(
                      onPressed: () => _name(context, ref),
                      icon: const Icon(Icons.person_outline),
                      label: Text(
                        cart.customerName ?? 'Add name',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  PopupMenuButton<OrderType>(
                    tooltip: 'Order type',
                    initialValue: cart.type,
                    onSelected: ref.read(cartProvider.notifier).setType,
                    itemBuilder: (_) => [
                      for (final t in OrderType.values)
                        PopupMenuItem(value: t, child: Text(t.label)),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: NahumSpace.sm,
                        vertical: NahumSpace.sm,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            cart.type.label,
                            style: text.labelLarge!.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                          Icon(Icons.arrow_drop_down, color: scheme.primary),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: cart.isEmpty
              ? const _EmptyOrder()
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: NahumSpace.lg,
                  ),
                  itemCount: cart.lines.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, i) =>
                      _LineRow(index: i, line: cart.lines[i]),
                ),
        ),
        Container(
          padding: const EdgeInsets.all(NahumSpace.lg),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: scheme.outline)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (cart.discount != null) ...[
                _SmallRow('Subtotal', cart.subtotal.format()),
                if (!cart.bill.vatExemption.isZero)
                  _SmallRow(
                    'Less: VAT exemption',
                    '−${cart.bill.vatExemption.format()}',
                  ),
                if (!cart.bill.specialDiscount.isZero)
                  _SmallRow(
                    'Less: 20% ${discountCodes(cart.discount!)} discount',
                    '−${cart.bill.specialDiscount.format()}',
                  ),
                if (!cart.bill.vatOnDiscount.isZero)
                  _SmallRow(
                    'Less: VAT on the discount',
                    '−${cart.bill.vatOnDiscount.format()}',
                  ),
                if (!cart.bill.otherDiscount.isZero)
                  _SmallRow(
                    'Less: ${(cart.discount! as ManualDiscount).kind.label}',
                    '−${cart.bill.otherDiscount.format()}',
                  ),
                const SizedBox(height: NahumSpace.xs),
              ],
              Row(
                children: [
                  Text('Total', style: text.titleLarge),
                  const Spacer(),
                  Text(cart.total.format(), style: text.headlineLarge!.tabular),
                ],
              ),
              if (!cart.isEmpty && cart.vatStatus == VatStatus.vatRegistered)
                Padding(
                  padding: const EdgeInsets.only(top: NahumSpace.xs),
                  child: Text(
                    'Includes VAT ${cart.bill.vatAmount.format()}',
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              const SizedBox(height: NahumSpace.md),
              FilledButton(
                onPressed: cart.isEmpty ? null : onPay,
                child: Text(
                  cart.isEmpty
                      ? 'Add items to start'
                      : 'Pay  ·  ${cart.total.format()}',
                ),
              ),
              if (!cart.isEmpty) ...[
                const SizedBox(height: NahumSpace.sm),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _discount(context, ref),
                        child: Text(
                          cart.discount == null
                              ? 'Discount'
                              : 'Discount: ${discountCodes(cart.discount!)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: NahumSpace.sm),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onSplit,
                        child: const Text('Split'),
                      ),
                    ),
                    const SizedBox(width: NahumSpace.sm),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onPayLater,
                        child: Text(
                          cart.editing != null ? 'Save' : 'Pay later',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _name(BuildContext context, WidgetRef ref) async {
    final cart = ref.read(cartProvider.notifier);
    final name = await showDialog<String>(
      context: context,
      builder: (_) =>
          _NameDialog(initial: ref.read(cartProvider).customerName ?? ''),
    );
    if (name != null) cart.setName(name);
  }

  Future<void> _discount(BuildContext context, WidgetRef ref) async {
    final cart = ref.read(cartProvider);
    final result = await showDiscountSheet(
      context,
      lines: cart.lines,
      current: cart.discount,
      vatStatus: cart.vatStatus,
    );
    if (result != null) {
      ref.read(cartProvider.notifier).setDiscount(result.discount);
    }
  }

  void _clearWithUndo(BuildContext context, WidgetRef ref) {
    final saved = ref.read(cartProvider);
    ref.read(cartProvider.notifier).clear();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            saved.editing != null
                ? 'Order #${saved.editing!.number} left as it was'
                : 'Order cleared',
          ),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => ref.read(cartProvider.notifier).restore(saved),
          ),
        ),
      );
  }
}

class _EmptyOrder extends StatelessWidget {
  const _EmptyOrder();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(NahumSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Ready when you are',
              style: TextStyle(
                fontFamily: 'packages/${NahumFonts.package}/${NahumFonts.hand}',
                fontSize: 22,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: NahumSpace.sm),
            Text(
              'Tap an item on the menu to add it.',
              style: text.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _LineRow extends ConsumerWidget {
  const _LineRow({required this.index, required this.line});

  final int index;
  final OrderLine line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.read(cartProvider.notifier);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final details = [
      if (line.item.variants.length > 1) line.variant.name,
      ...line.modifiers.map((m) => m.name),
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NahumSpace.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.item.name, style: text.titleMedium),
                if (details.isNotEmpty)
                  Text(
                    details,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: NahumSpace.xs),
                Text(line.total.format(), style: text.bodyMedium!.tabular),
              ],
            ),
          ),
          IconButton(
            tooltip: line.quantity == 1 ? 'Remove' : 'One less',
            onPressed: () {
              if (line.quantity > 1) {
                cart.setQuantity(index, line.quantity - 1);
                return;
              }
              final removed = cart.removeAt(index);
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text('${removed.item.name} removed'),
                    action: SnackBarAction(
                      label: 'Undo',
                      onPressed: () => cart.insertAt(index, removed),
                    ),
                  ),
                );
            },
            icon: Icon(
              line.quantity == 1
                  ? Icons.delete_outline
                  : Icons.remove_circle_outline,
            ),
          ),
          SizedBox(
            width: 28,
            child: Text(
              '${line.quantity}',
              textAlign: TextAlign.center,
              style: text.titleMedium!.tabular,
            ),
          ),
          IconButton(
            tooltip: 'One more',
            onPressed: () => cart.setQuantity(index, line.quantity + 1),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}

/// Compact bar shown on phones in place of the side panel.
class CartBar extends ConsumerWidget {
  const CartBar({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    if (cart.isEmpty) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(NahumSpace.md),
        child: FilledButton(
          onPressed: onOpen,
          child: Text(
            'View order (${cart.itemCount})  ·  ${cart.total.format()}',
          ),
        ),
      ),
    );
  }
}

/// "SC", "SC + PWD" or "Promo", for short labels.
String discountCodes(OrderDiscount discount) => switch (discount) {
  final StatutoryDiscount d => {
    for (final h in d.holders) h.type.code,
  }.join(' + '),
  final ManualDiscount d => d.kind.label,
};

class _SmallRow extends StatelessWidget {
  const _SmallRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium!;
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: style.tabular),
      ],
    );
  }
}

/// The name to call out when the order is ready.
class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Name for the order'),
      content: TextField(
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Name to call out',
          border: OutlineInputBorder(),
        ),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        if (widget.initial.isNotEmpty)
          TextButton(
            onPressed: () => Navigator.pop(context, ''),
            child: const Text('Remove'),
          ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _name.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
