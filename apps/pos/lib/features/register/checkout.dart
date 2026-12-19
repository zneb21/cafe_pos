import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../data/ids.dart';
import '../../data/providers.dart';
import '../audit/audit.dart';
import '../day/day_providers.dart';
import '../history/history_providers.dart';
import '../money/money_providers.dart';
import '../payments/payment_photos.dart';
import '../staff/staff_providers.dart';
import '../queue/queue_providers.dart';
import 'cart.dart';
import 'payment.dart';

/// The number the next order will get, for the order header.
final nextOrderNumberProvider = FutureProvider<int>((ref) {
  final db = ref.watch(databaseProvider);
  return db.nextOrderNumber(ref.watch(clockProvider)());
});

/// Every saved order that still has a balance, oldest first.
final unpaidOrdersProvider = FutureProvider<List<Order>>(
  (ref) => ref.watch(databaseProvider).unpaidOrders(),
);

/// A finished sale, for the "done" message.
final class Sale {
  const Sale({required this.order, required this.photoSaved});

  final Order order;

  /// False if a photo was taken but could not be kept. The sale itself is
  /// saved either way.
  final bool photoSaved;

  Payment get payment => order.payments.last;
}

final checkoutProvider = Provider<Checkout>(Checkout.new);

/// Turns the cart and a payment into a saved order.
class Checkout {
  Checkout(this._ref);

  final Ref _ref;

  /// The order in the cart, paid now.
  Future<Sale> sell(CartState cart, PaymentResult result) async {
    final sale = await _record(await _orderFrom(cart), result);
    await _logDiscount(sale.order);
    return sale;
  }

  /// The order in the cart, saved under [customerName] to be paid later
  /// (as a tab, or to split the bill part by part).
  Future<Order> saveForLater(CartState cart, String customerName) async {
    final order = (await _orderFrom(
      cart,
    )).savePayLater(PayLater.tab, customerName: customerName.trim());
    await _ref.read(databaseProvider).saveOrder(order);
    await _logDiscount(order);
    _refresh();
    return order;
  }

  /// Pays what is still owed on a saved order, or [portion] of it when
  /// the bill is split.
  Future<Sale> settle(Order order, PaymentResult result, {Money? portion}) =>
      _record(order, result, portion: portion);

  /// Adds a receipt photo to a payment made earlier, for a slip that
  /// arrives late. Returns false if the photo could not be kept.
  Future<bool> addPhoto(String paymentId, Uint8List bytes) async {
    final ok = await _keepPhoto(paymentId, bytes);
    _refresh();
    return ok;
  }

  /// A new order from the cart, or the saved order it is adding to.
  Future<Order> _orderFrom(CartState cart) async {
    final now = _ref.read(clockProvider)();
    final editing = cart.editing;
    if (editing == null) {
      return Order(
        id: newId(),
        number: await _ref.read(databaseProvider).nextOrderNumber(now),
        createdAt: now,
        lines: cart.lines,
        staffId: _ref.read(currentStaffProvider)?.id,
        discount: cart.discount,
        customerName: cart.customerName,
        type: cart.type,
      );
    }
    // New items need making, even if the first ones were already served.
    final added =
        cart.itemCount > editing.lines.fold(0, (n, l) => n + l.quantity);
    if (added && editing.prepStage != PrepStage.queued) {
      await _ref
          .read(databaseProvider)
          .setPrepStage(editing.id, PrepStage.queued, now);
    }
    return Order(
      id: editing.id,
      number: editing.number,
      createdAt: editing.createdAt,
      lines: cart.lines,
      customerName: cart.customerName ?? editing.customerName,
      customerId: editing.customerId,
      payLater: editing.payLater,
      staffId: editing.staffId,
      discount: cart.discount,
      prepStage: added ? PrepStage.queued : editing.prepStage,
      prepAt: editing.prepAt,
      type: cart.type,
    );
  }

  Future<Sale> _record(
    Order order,
    PaymentResult result, {
    Money? portion,
  }) async {
    final reference = result.reference?.trim();
    final paid = order.pay(
      paymentId: newId(),
      method: result.method,
      tendered: result.received,
      at: _ref.read(clockProvider)(),
      reference: reference == null || reference.isEmpty ? null : reference,
      staffId: _ref.read(currentStaffProvider)?.id,
      portion: portion,
    );
    await _ref.read(databaseProvider).saveOrder(paid);

    var photoSaved = true;
    if (result.photo != null) {
      photoSaved = await _keepPhoto(paid.payments.last.id, result.photo!);
    }
    _refresh();
    return Sale(order: paid, photoSaved: photoSaved);
  }

  Future<void> _logDiscount(Order order) async {
    final d = order.discount;
    if (d == null) return;
    final what = switch (d) {
      final StatutoryDiscount s => [
        for (final h in s.holders) '${h.type.code} ${h.idNumber}, ${h.name}',
      ].join('; '),
      final ManualDiscount m => '${m.kind.label}: ${m.reason}',
    };
    await _ref
        .read(auditProvider)
        .record(
          AuditAction.discountGiven,
          'Order #${order.number}: $what',
          orderId: order.id,
          amount: order.subtotal - order.total,
        );
  }

  void _refresh() {
    _ref.invalidate(nextOrderNumberProvider);
    _ref.invalidate(unpaidOrdersProvider);
    _ref.invalidate(paymentPhotosProvider);
    _ref.invalidate(moneySummaryProvider);
    _ref.invalidate(todayMoneyProvider);
    _ref.invalidate(uncheckedPaymentsProvider);
    _ref.invalidate(historyOrdersProvider);
    _ref.invalidate(orderDetailProvider);
    _ref.invalidate(prepQueueProvider);
  }

  Future<bool> _keepPhoto(String paymentId, Uint8List bytes) async {
    final store = _ref.read(photoStoreProvider);
    String? fileName;
    try {
      fileName = await store.save(paymentId, bytes);
      await _ref.read(databaseProvider).addPaymentPhoto(paymentId, fileName);
      return true;
    } catch (e, s) {
      debugPrint('Could not keep the receipt photo: $e\n$s');
      if (fileName != null) {
        try {
          await store.delete(fileName);
        } catch (_) {
          // Nothing more to do: the file is unused either way.
        }
      }
      return false;
    }
  }
}
