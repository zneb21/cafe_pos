import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../data/ids.dart';
import '../../data/providers.dart';
import '../payments/payment_photos.dart';
import 'payment.dart';

/// The number the next order will get, for the order header.
final nextOrderNumberProvider = FutureProvider<int>((ref) {
  final db = ref.watch(databaseProvider);
  return db.nextOrderNumber(ref.watch(clockProvider)());
});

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

  Future<Sale> sell(List<OrderLine> lines, PaymentResult result) async {
    final db = _ref.read(databaseProvider);
    final now = _ref.read(clockProvider)();
    final reference = result.reference?.trim();

    final order =
        Order(
          id: newId(),
          number: await db.nextOrderNumber(now),
          createdAt: now,
          lines: lines,
        ).pay(
          paymentId: newId(),
          method: result.method,
          tendered: result.received,
          at: now,
          reference: reference == null || reference.isEmpty ? null : reference,
        );
    await db.saveOrder(order);

    var photoSaved = true;
    if (result.photo != null) {
      photoSaved = await _keepPhoto(order.payments.last.id, result.photo!);
    }

    _ref.invalidate(nextOrderNumberProvider);
    _ref.invalidate(paymentPhotosProvider);
    return Sale(order: order, photoSaved: photoSaved);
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
