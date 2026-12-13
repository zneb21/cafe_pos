import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../common/day_choice.dart';
import '../../data/providers.dart';

final historyDayProvider = NotifierProvider<DayChoice, DateTime>(DayChoice.new);

final historyQueryProvider = NotifierProvider<HistoryQuery, String>(
  HistoryQuery.new,
);

class HistoryQuery extends Notifier<String> {
  @override
  String build() => '';

  void set(String query) => state = query;
}

final historyOrdersProvider = FutureProvider<List<Order>>((ref) async {
  final day = ref.watch(historyDayProvider);
  final orders = await ref.watch(databaseProvider).ordersOn(day);
  return orders.reversed.toList(); // newest first
});

/// One order with its receipt photos, for the order page.
final orderDetailProvider = FutureProvider.family<OrderDetail?, String>((
  ref,
  id,
) async {
  final db = ref.watch(databaseProvider);
  final order = await db.order(id);
  if (order == null) return null;
  return OrderDetail(
    order,
    await db.paymentPhotoEntries(orderId: id),
    receiptNumber: await db.receiptNumberOf(id),
  );
});

final class OrderDetail {
  const OrderDetail(this.order, this.photos, {this.receiptNumber});

  final Order order;
  final List<PaymentPhotoEntry> photos;

  /// The booklet number written for this order, if recorded.
  final String? receiptNumber;
}

/// Whether [order] matches what was typed: an order number ("12" or
/// "#12"), part of a name or item, or an amount in pesos ("220").
bool matchesQuery(Order order, String query) {
  final q = query.trim().toLowerCase().replaceFirst('#', '');
  if (q.isEmpty) return true;
  if (order.number.toString() == q) return true;
  final pesos = double.tryParse(q.replaceAll(',', '').replaceAll('₱', ''));
  if (pesos != null && order.total.centavos == (pesos * 100).round()) {
    return true;
  }
  if (order.customerName?.toLowerCase().contains(q) ?? false) return true;
  return order.lines.any((l) => l.item.name.toLowerCase().contains(q));
}
