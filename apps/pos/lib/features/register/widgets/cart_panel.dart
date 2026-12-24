import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../cart.dart';
import '../checkout.dart';
import '../quick_picks.dart';
import '../../tables/table_providers.dart';
import '../../customers/customer_picker.dart';
import '../../customers/customer_strip.dart';
import '../../settings/settings_providers.dart';
import '../../shelf/shelf_providers.dart';
import '../menu_provider.dart';
import 'discount_sheet.dart';

/// The order as a paper slip taped to the counter. It grows as items are
/// added and slides away when the order is finished.
class CartPanel extends ConsumerWidget {
  const CartPanel({
    super.key,
    required this.onPay,
    required this.onPayLater,
    required this.onSplit,
    required this.onEdit,
    required this.onSameAgain,
  });

  final VoidCallback onPay;

  /// Saves the order and opens it to be paid part by part.
  final VoidCallback onSplit;

  /// Saves the order under the customer's name, unpaid.
  final VoidCallback onPayLater;

  /// Opens a line to change its size, extras or note.
  final void Function(int index) onEdit;

  /// Starts this order with what was ordered last.
  final void Function(Order last) onSameAgain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final slip = ref.read(cartProvider.notifier).slip;
    final number = ref.watch(nextOrderNumberProvider).value;
    final still = MediaQuery.disableAnimationsOf(context);

    return ColoredBox(
      color: NahumLook.of(context).counter,
      child: Padding(
        padding: const EdgeInsets.all(NahumSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: still ? Duration.zero : NahumMotion.slow,
                switchInCurve: NahumMotion.easeOut,
                switchOutCurve: NahumMotion.easeOut.flipped,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.topCenter,
                  children: [...previous, ?current],
                ),
                // The finished slip leaves over the top; the next one is
                // already lying there.
                transitionBuilder: (child, animation) =>
                    child.key == ValueKey(slip)
                    ? FadeTransition(opacity: animation, child: child)
                    : SlideTransition(
                        position: Tween(
                          begin: const Offset(0, -1.1),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                child: Align(
                  key: ValueKey(slip),
                  alignment: Alignment.topCenter,
                  child: PaperSlip(child: _slip(context, ref, cart, number)),
                ),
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
                  _Secondary(
                    cart.discount == null
                        ? 'Discount'
                        : 'Discount: ${discountCodes(cart.discount!)}',
                    () => _discount(context, ref),
                  ),
                  const SizedBox(width: NahumSpace.sm),
                  _Secondary('Split', onSplit),
                  const SizedBox(width: NahumSpace.sm),
                  _Secondary(
                    cart.editing != null ? 'Save' : 'Pay later',
                    onPayLater,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _slip(
    BuildContext context,
    WidgetRef ref,
    CartState cart,
    int? number,
  ) {
    final tableName = cart.tableId == null
        ? null
        : (ref.watch(tableStatusesProvider).value ?? const [])
                  .where((s) => s.table.id == cart.tableId)
                  .firstOrNull
                  ?.table
                  .name ??
              'Table';
    final apps = [
      for (final a
          in ref.watch(cafeSettingsProvider).value?.deliveryApps ??
              const <DeliveryApp>[])
        if (a.enabled) a,
    ];
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        NahumSpace.md,
        NahumSpace.lg,
        NahumSpace.md,
        NahumSpace.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (tableName != null)
                Padding(
                  padding: const EdgeInsets.only(right: NahumSpace.sm),
                  child: Chip(
                    avatar: const Icon(Icons.table_restaurant_outlined),
                    label: Text(tableName),
                  ),
                ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: TextButton.icon(
                  onPressed: () => _name(context, ref),
                  icon: Icon(
                    cart.customerId == null
                        ? Icons.person_outline
                        : Icons.local_cafe,
                  ),
                  label: Text(
                    cart.customerName ?? 'Add name',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              PopupMenuButton<({OrderType type, DeliveryApp? app})>(
                tooltip: 'Order type',
                onSelected: (c) => ref
                    .read(cartProvider.notifier)
                    .setType(
                      c.type,
                      app: c.app,
                      menu: switch (ref.read(menuProvider).value) {
                        null => null,
                        final menu => withShelf(
                          menu,
                          ref.read(shelfProvider).value ?? const [],
                        ),
                      },
                    ),
                itemBuilder: (_) => [
                  for (final t in OrderType.values)
                    PopupMenuItem(
                      value: (type: t, app: null),
                      child: Text(t.label),
                    ),
                  for (final a in apps)
                    PopupMenuItem(
                      value: (type: OrderType.delivery, app: a),
                      child: Text(a.name),
                    ),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: NahumSpace.sm,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        cart.channel ?? cart.type.label,
                        style: text.labelLarge!.copyWith(color: scheme.primary),
                      ),
                      Icon(Icons.arrow_drop_down, color: scheme.primary),
                    ],
                  ),
                ),
              ),
            ],
          ),
          CustomerStrip(cart: cart),
          if (cart.isEmpty)
            Flexible(child: _EmptyOrder(onSameAgain: onSameAgain))
          else ...[
            const DottedRule(),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: cart.lines.length,
                separatorBuilder: (_, _) => const DottedRule(),
                itemBuilder: (context, i) => _LineRow(
                  index: i,
                  line: cart.lines[i],
                  onEdit: () => onEdit(i),
                ),
              ),
            ),
            const DottedRule(),
            const SizedBox(height: NahumSpace.sm),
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
            AmountRow('Total', cart.total.format()),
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
          ],
        ],
      ),
    );
  }

  Future<void> _name(BuildContext context, WidgetRef ref) async {
    final cart = ref.read(cartProvider.notifier);
    final who = await askWhoFor(
      context,
      initial: ref.read(cartProvider).customerName ?? '',
    );
    if (who == null) return;
    if (who.customer case final customer?) {
      cart.setCustomer(customer);
    } else if (who.name.trim() != ref.read(cartProvider).customerName) {
      cart.setName(who.name);
    }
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

/// One of the quieter buttons under Pay. The label shrinks before it would
/// be cut off.
class _Secondary extends StatelessWidget {
  const _Secondary(this.label, this.onPressed);

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Expanded(
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: NahumSpace.sm),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      onPressed: onPressed,
      child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
    ),
  );
}

class _EmptyOrder extends ConsumerWidget {
  const _EmptyOrder({required this.onSameAgain});

  final void Function(Order last) onSameAgain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final last = ref.watch(lastOrderProvider).value;
    return EmptyNote(
      compact: true,
      title: 'Ready when you are',
      body: 'Tap a price to add it, or a name to change it first.',
      action: last == null
          ? null
          : TextButton.icon(
              onPressed: () => onSameAgain(last),
              icon: const Icon(Icons.replay),
              label: Text('Same as order #${last.number}'),
            ),
    );
  }
}

class _LineRow extends ConsumerWidget {
  const _LineRow({
    required this.index,
    required this.line,
    required this.onEdit,
  });

  final int index;
  final OrderLine line;
  final VoidCallback onEdit;

  void _remove(BuildContext context, WidgetRef ref) {
    final cart = ref.read(cartProvider.notifier);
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
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.read(cartProvider.notifier);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final details = [
      if (line.item.variants.length > 1) line.variant.name,
      ...line.modifiers.map((m) => m.name),
    ].join(' · ');

    return Dismissible(
      key: ValueKey(line.choiceKey),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: NahumSpace.md),
        color: scheme.errorContainer,
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) => _remove(context, ref),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onEdit,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: NahumSpace.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line.item.name, style: text.titleMedium),
                    if (details.isNotEmpty)
                      Text(
                        details,
                        style: text.bodySmall!.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    if (line.note != null)
                      Text(
                        '“${line.note}”',
                        style: text.bodySmall!.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    Text(line.total.format(), style: text.bodyMedium!.tabular),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: line.quantity == 1 ? 'Remove' : 'One less',
            onPressed: () => line.quantity > 1
                ? cart.setQuantity(index, line.quantity - 1)
                : _remove(context, ref),
            icon: Icon(
              line.quantity == 1
                  ? Icons.delete_outline
                  : Icons.remove_circle_outline,
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24),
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
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: onOpen,
            child: Text(
              'View order (${cart.itemCount})  ·  ${cart.total.format()}',
            ),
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
