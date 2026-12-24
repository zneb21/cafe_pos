import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../data/providers.dart';
import '../register/checkout.dart';
import '../register/resume.dart';
import '../register/widgets/pay_sheet.dart';
import '../register/widgets/sale_done_dialog.dart';
import '../../common/problem.dart';
import '../../data/problem_log.dart';

/// Orders saved to pay later, grouped by customer, oldest first.
class UnpaidScreen extends ConsumerWidget {
  const UnpaidScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unpaid = ref.watch(unpaidOrdersProvider);
    return Scaffold(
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
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(NahumSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline, size: 48, color: scheme.secondary),
            const SizedBox(height: NahumSpace.md),
            Text('Everyone has paid', style: text.titleLarge),
            const SizedBox(height: NahumSpace.sm),
            Text(
              'Orders saved with "Pay later" wait here until they are paid.',
              style: text.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _UnpaidList extends ConsumerWidget {
  const _UnpaidList({required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;

    // One group per customer (names match ignoring case), in the order of
    // each customer's oldest unpaid order.
    final groups = <String, List<Order>>{};
    for (final o in orders) {
      groups.putIfAbsent(o.customerName!.trim().toLowerCase(), () => []).add(o);
    }
    final total = Money.sum(orders.map((o) => o.balance));

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(NahumSpace.md),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: NahumSpace.sm,
                vertical: NahumSpace.sm,
              ),
              child: Row(
                children: [
                  Text('Still owed', style: text.titleMedium),
                  const Spacer(),
                  Text(total.format(), style: text.headlineMedium!.tabular),
                ],
              ),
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
    final result = await showPaySheet(context, due: order.balance);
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
          FilledButton.tonal(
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

/// Asks for the customer's name and returns it, or null if cancelled.
Future<String?> askPayLaterName(BuildContext context, {String? initial}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _PayLaterDialog(initial: initial),
    );

class _PayLaterDialog extends StatefulWidget {
  const _PayLaterDialog({this.initial});

  final String? initial;

  @override
  State<_PayLaterDialog> createState() => _PayLaterDialogState();
}

class _PayLaterDialogState extends State<_PayLaterDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid => _name.text.trim().isNotEmpty;

  void _save() {
    if (_valid) Navigator.pop(context, _name.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Pay later'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'The order is saved and still gets made. '
            'You\'ll find it under Unpaid.',
          ),
          const SizedBox(height: NahumSpace.md),
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Customer name',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _save(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _valid ? _save : null,
          child: const Text('Save order'),
        ),
      ],
    );
  }
}
