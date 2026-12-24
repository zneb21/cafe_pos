import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../common/forms.dart';
import '../../common/problem.dart';
import '../../data/file_access.dart';
import '../../data/problem_log.dart';
import '../../data/providers.dart';
import '../history/history_screen.dart';
import '../history/order_detail_screen.dart';
import '../register/cart.dart';
import '../settings/settings_providers.dart';
import '../staff/staff_providers.dart';
import 'customer_editor.dart';
import 'customer_providers.dart';
import 'customer_strip.dart';
import 'settle.dart';
import 'vouchers_screen.dart';

/// One regular: what to know, what they owe, and what they like.
class CustomerScreen extends ConsumerWidget {
  const CustomerScreen({super.key, required this.id});

  final String id;

  void _open(BuildContext context, Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  Future<void> _saveRecord(
    BuildContext context,
    WidgetRef ref,
    CustomerCard card,
  ) async {
    final words = await ref.read(customerActionsProvider).record(card);
    await ref
        .read(fileAccessProvider)
        .save(
          'cafe-nahum-customer-record.txt',
          utf8.encode(words),
          mimeType: 'text/plain',
        );
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    CustomerCard card,
  ) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${card.customer.name}?'),
        content: const Text(
          'Their name, number, birthday, notes and stamps are deleted. Their '
          'orders stay in the sales without a name. An ID used for a senior '
          'or PWD discount stays, because the BIR requires it.\n\n'
          'This cannot be undone. Backups made before today still have them, '
          'so delete old copies you no longer need.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep them'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (sure != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final cart = ref.read(cartProvider);
      if (cart.customerId == id) ref.read(cartProvider.notifier).setName(null);
      await ref.read(customerActionsProvider).forget(id);
      navigator.pop();
    } on StateError catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Settle first: ${e.message}')),
      );
    } catch (e, s) {
      ProblemLog.add(e, s);
      messenger.showSnackBar(
        const SnackBar(content: Text('They were not removed. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded = ref.watch(customerCardProvider(id));
    final card = loaded.value;
    if (card == null) {
      return FormPage(
        title: 'Customer',
        children: [
          if (loaded.hasError)
            LoadProblem(
              'Could not load this customer.',
              error: loaded.error!,
              stack: loaded.stackTrace,
              onRetry: () => ref.invalidate(customerCardProvider(id)),
            )
          else if (!loaded.isLoading)
            const EmptyNote(title: 'They are no longer in the list'),
        ],
      );
    }

    final c = card.customer;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final orders = ref.watch(customerOrdersProvider(id)).value ?? const [];
    final unpaid = ref.watch(_unpaidOfProvider(id)).value ?? const <Order>[];
    final credit = ref.watch(creditProvider(id)).value;
    final usual = usualOf(orders);
    final needed = ref.watch(cafeSettingsProvider).value?.stampsNeeded ?? 0;
    final manages =
        ref.watch(currentStaffProvider)?.role.canManageAccounts ?? false;

    return FormPage(
      title: c.name,
      actions: [
        IconButton(
          tooltip: 'Edit',
          onPressed: () => _open(context, CustomerEditor(customer: c)),
          icon: const Icon(Icons.edit_outlined),
        ),
        PopupMenuButton<VoidCallback>(
          tooltip: 'More',
          onSelected: (action) => action(),
          itemBuilder: (_) => [
            if (manages && needed > 0)
              PopupMenuItem(
                value: () => _changeStamps(context, ref),
                child: const Text('Add stamps from a paper card'),
              ),
            PopupMenuItem(
              value: () => addCreditFlow(context, ref, c),
              child: const Text('Add store credit'),
            ),
            if (manages) ...[
              PopupMenuItem(
                value: () => _saveRecord(context, ref, card),
                child: const Text('Save all we keep about them'),
              ),
              PopupMenuItem(
                value: () => _remove(context, ref, card),
                child: const Text('Remove them'),
              ),
            ],
          ],
        ),
      ],
      children: [
        if (c.allergies != null)
          Row(
            children: [
              Icon(Icons.warning_amber, color: scheme.error),
              const SizedBox(width: NahumSpace.sm),
              Expanded(
                child: Text(
                  'Allergies: ${c.allergies}',
                  style: text.titleMedium!.copyWith(color: scheme.error),
                ),
              ),
            ],
          ),
        if (usual != null)
          Text('Usually: ${lineWords(usual)}', style: text.titleMedium),
        Hint(
          [
            card.visits == 1 ? '1 order' : '${card.visits} orders',
            ?c.phone,
            if (c.birthday != null)
              'Birthday ${formatDay(DateTime(2000, c.birthday!.month, c.birthday!.day)).split(', ').last}',
            ?c.note,
          ].join('  ·  '),
        ),
        const SizedBox(height: NahumSpace.md),
        if (needed > 0) StampCard(stamps: card.stamps, needed: needed),
        if (credit != null) ...[
          const SizedBox(height: NahumSpace.lg),
          AmountRow('Store credit', credit.balance.format()),
          if (manages)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => giveBackFlow(context, ref, credit),
                child: const Text('Give it back'),
              ),
            ),
        ],
        if (unpaid.isNotEmpty) ...[
          const SizedBox(height: NahumSpace.lg),
          AmountRow('Still owed', card.owed.format()),
          if (c.creditLimit != null)
            Hint('They may owe up to ${c.creditLimit!.format()}.'),
          const SizedBox(height: NahumSpace.sm),
          OwedActions(orders: unpaid),
        ],
        const SizedBox(height: NahumSpace.lg),
        Text('Orders', style: text.titleLarge),
        if (orders.isEmpty)
          const Hint('None yet.')
        else
          for (final o in orders)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                [
                  for (final l in o.lines)
                    l.quantity == 1
                        ? l.item.name
                        : '${l.quantity}× ${l.item.name}',
                ].join(', '),
              ),
              subtitle: Text(
                '${formatDay(o.createdAt)}  ·  ${orderStatusLabel(o)}',
              ),
              trailing: Text(o.total.format(), style: text.titleSmall!.tabular),
              onTap: () => _open(context, OrderDetailScreen(orderId: o.id)),
            ),
      ],
    );
  }

  Future<void> _changeStamps(BuildContext context, WidgetRef ref) async {
    final by = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Stamps on the paper card'),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NahumSpace.lg),
            child: Wrap(
              spacing: NahumSpace.sm,
              runSpacing: NahumSpace.sm,
              children: [
                for (var i = 1; i <= 10; i++)
                  ActionChip(
                    label: Text('$i'),
                    onPressed: () => Navigator.pop(context, i),
                  ),
                ActionChip(
                  label: const Text('Take 1 off'),
                  onPressed: () => Navigator.pop(context, -1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (by == null) return;
    await ref
        .read(customerActionsProvider)
        .changeStamps(id, by, by > 0 ? 'From a paper card' : 'Correction');
  }
}

/// Every unpaid order of one customer, oldest first.
final _unpaidOfProvider = FutureProvider.family<List<Order>, String>((
  ref,
  id,
) async {
  // Follows the card, which is renewed after every order and payment.
  ref.watch(customerCardProvider(id));
  return [
    for (final o in await ref.watch(databaseProvider).unpaidOrders())
      if (o.customerId == id) o,
  ];
});

/// Taking a payment for several orders, reminding, and giving up.
class OwedActions extends ConsumerWidget {
  const OwedActions({super.key, required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final manages =
        ref.watch(currentStaffProvider)?.role.canManageAccounts ?? false;
    return Wrap(
      spacing: NahumSpace.sm,
      runSpacing: NahumSpace.sm,
      children: [
        FilledButton(
          onPressed: () => settleFlow(context, ref, orders),
          child: const Text('Take a payment'),
        ),
        OutlinedButton.icon(
          onPressed: () => copyReminder(context, ref, orders),
          icon: const Icon(Icons.copy_outlined),
          label: const Text('Copy a reminder'),
        ),
        if (manages)
          TextButton(
            onPressed: () => writeOffFlow(context, ref, orders),
            child: const Text('Give up on it'),
          ),
      ],
    );
  }
}
