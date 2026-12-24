import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/day_choice.dart';
import '../../common/format.dart';
import 'history_providers.dart';
import 'order_detail_screen.dart';
import '../../common/problem.dart';

/// Every order of a day, newest first, with search.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(historyOrdersProvider);
    final query = ref.watch(historyQueryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  NahumSpace.md,
                  NahumSpace.sm,
                  NahumSpace.md,
                  0,
                ),
                child: DayPickerBar(provider: historyDayProvider),
              ),
              Padding(
                padding: const EdgeInsets.all(NahumSpace.md),
                child: SearchBar(
                  hintText: 'Order number, name, item or amount',
                  leading: const Icon(Icons.search),
                  elevation: const WidgetStatePropertyAll(0),
                  onChanged: ref.read(historyQueryProvider.notifier).set,
                ),
              ),
              Expanded(
                child: orders.when(
                  data: (list) {
                    final shown = [
                      for (final o in list)
                        if (matchesQuery(o, query)) o,
                    ];
                    if (shown.isEmpty) {
                      return Center(
                        child: Text(
                          list.isEmpty
                              ? 'No orders on this day.'
                              : 'No orders match "$query".',
                        ),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: NahumSpace.md,
                      ),
                      itemCount: shown.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, i) => _OrderRow(order: shown[i]),
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, s) => LoadProblem(
                    'Could not load the orders.',
                    error: e,
                    stack: s,
                    onRetry: () => ref.invalidate(historyOrdersProvider),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A short status for an order: "Paid · GCash", "Unpaid", "Voided".
String orderStatusLabel(Order order) => switch (order.status) {
  OrderStatus.paid =>
    'Paid  ·  ${{for (final p in order.payments) p.method.name}.join(' + ')}'
        '${order.refunds.isEmpty ? '' : '  ·  ${order.refunded.format()} refunded'}',
  OrderStatus.partlyPaid => '${order.balance.format()} still owed',
  OrderStatus.unpaid => 'Unpaid',
  OrderStatus.voided => 'Voided',
  OrderStatus.open => 'Not paid',
};

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final owed = order.balance > Money.zero;
    final items = order.lines
        .map(
          (l) => l.quantity > 1 ? '${l.quantity}× ${l.item.name}' : l.item.name,
        )
        .join(', ');

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: NahumSpace.xs),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => OrderDetailScreen(orderId: order.id),
        ),
      ),
      title: Text(
        [
          'Order #${order.number}',
          formatTime(order.createdAt),
          ?order.customerName,
        ].join('  ·  '),
        style: text.titleMedium,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(items, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(
            orderStatusLabel(order),
            style: text.bodySmall!.copyWith(
              color: owed ? scheme.error : scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      trailing: Text(
        order.total.format(),
        style: text.titleMedium!.tabular.copyWith(
          decoration: order.isVoided ? TextDecoration.lineThrough : null,
        ),
      ),
    );
  }
}
