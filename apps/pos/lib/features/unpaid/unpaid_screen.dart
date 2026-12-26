import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../data/providers.dart';
import '../customers/customer_screen.dart';
import '../customers/settle.dart';
import '../register/checkout.dart';
import '../register/resume.dart';
import '../register/widgets/pay_sheet.dart';
import '../register/widgets/sale_done_dialog.dart';
import '../staff/staff_providers.dart';
import '../../common/problem.dart';
import '../../data/problem_log.dart';

/// Orders saved to pay later, grouped by customer, oldest first.
class UnpaidScreen extends ConsumerWidget {
  const UnpaidScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unpaid = ref.watch(unpaidOrdersProvider);
    return NahumPage(
      appBar: AppBar(title: const Text('Unpaid orders')),
      body: unpaid.when(
        data: (orders) =>
            orders.isEmpty ? const _AllPaid() : _UnpaidList(orders: orders),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => LoadProblem(
          'Could not load the orders.',
          error: e,
          stack: s,
          onRetry: () => ref.invalidate(unpaidOrdersProvider),
        ),
      ),
    );
  }
}

class _AllPaid extends StatelessWidget {
  const _AllPaid();

  @override
  Widget build(BuildContext context) {
    return const EmptyNote(
      title: 'Everyone has paid',
      body: 'Orders saved with "Pay later" wait here until they are paid.',
    );
  }
}

class _UnpaidList extends ConsumerWidget {
  const _UnpaidList({required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // One group per customer (names match ignoring case), in the order of
    // each customer's oldest unpaid order.
    final groups = <String, List<Order>>{};
    for (final o in orders) {
      groups
          .putIfAbsent(
            o.customerId ?? o.customerName!.trim().toLowerCase(),
            () => [],
          )
          .add(o);
    }
    final total = Money.sum(orders.map((o) => o.balance));

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: ListView(
          padding: const EdgeInsets.all(NahumSpace.md),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: NahumSpace.sm,
                vertical: NahumSpace.sm,
              ),
              child: AmountRow('Still owed', total.format()),
            ),
            for (final group in groups.values) _CustomerCard(orders: group),
          ],
        ),
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final owed = Money.sum(orders.map((o) => o.balance));
    return Card(
      margin: const EdgeInsets.only(top: NahumSpace.md),
      child: Padding(
        padding: const EdgeInsets.all(NahumSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    orders.first.customerName!,
                    style: text.titleLarge,
                  ),
                ),
                Text(owed.format(), style: text.titleLarge!.tabular),
              ],
            ),
            if (orders.any((o) => o.payLater == PayLater.account))
              Text('On their account', style: text.bodySmall),
            if (orders.length > 1 || orders.first.customerId != null) ...[
              const SizedBox(height: NahumSpace.sm),
              OwedActions(orders: orders),
            ],
            for (final (i, order) in orders.indexed) ...[
              if (i > 0) const Divider(),
              _UnpaidOrderRow(order: order),
            ],
          ],
        ),
      ),
    );
  }
}

class _UnpaidOrderRow extends ConsumerWidget {
  const _UnpaidOrderRow({required this.order});

  final Order order;

  Future<void> _settle(BuildContext context, WidgetRef ref) async {
    final result = await showPaySheet(
      context,
      due: order.balance,
      customerId: order.customerId,
    );
    if (result == null || !context.mounted) return;
    final Sale sale;
    try {
      sale = await ref.read(checkoutProvider).settle(order, result);
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('The payment was not saved. Try again.')),
        );
      }
      return;
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => SaleDoneDialog(sale: sale, actionLabel: 'Done'),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final db = ref.watch(databaseProvider);
    final now = ref.watch(clockProvider)();
    final days = _daysBetween(
      db.businessDay.dateOf(order.createdAt),
      db.businessDay.dateOf(now),
    );
    final age = UnpaidAge.of(days);
    final items = order.lines
        .map(
          (l) => l.quantity > 1 ? '${l.quantity}× ${l.item.name}' : l.item.name,
        )
        .join(', ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NahumSpace.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order #${order.number}  ·  '
                  '${formatDay(order.createdAt)}, ${formatTime(order.createdAt)}',
                  style: text.titleSmall,
                ),
                Text(
                  items,
                  style: text.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: NahumSpace.xs),
                Text(
                  [
                    age.label,
                    if (order.paid > Money.zero)
                      '${order.paid.format()} paid so far',
                  ].join('  ·  '),
                  style: text.bodySmall!.copyWith(
                    color: age == UnpaidAge.today
                        ? scheme.onSurfaceVariant
                        : scheme.error,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: NahumSpace.md),
          FilledButton(
            onPressed: () => _settle(context, ref),
            child: Text('Pay  ·  ${order.balance.format()}'),
          ),
          PopupMenuButton<void Function()>(
            tooltip: 'More for order #${order.number}',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              if (order.payments.isEmpty)
                PopupMenuItem(
                  value: () => addItemsTo(context, ref, order),
                  child: const Text('Add items'),
                ),
              PopupMenuItem(
                value: () => openSplitBill(context, order),
                child: const Text('Split the bill'),
              ),
              if (ref.read(currentStaffProvider)?.role.canManageAccounts ??
                  false)
                PopupMenuItem(
                  value: () => writeOffFlow(context, ref, [order]),
                  child: const Text('Give up on it'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
}
