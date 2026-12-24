import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../common/format.dart';
import '../../data/ids.dart';
import '../../data/providers.dart';
import '../audit/audit.dart';
import '../customers/customer_providers.dart';
import '../order_refresh.dart';
import '../register/cart.dart';
import '../register/checkout.dart';
import '../register/payment.dart';
import '../settings/settings_providers.dart';

/// Cakes still to be picked up, soonest first.
final openCakesProvider = FutureProvider<List<CakeOrder>>(
  (ref) => ref.watch(databaseProvider).openCakes(),
);

/// Picked up or cancelled.
final pastCakesProvider = FutureProvider<List<CakeOrder>>(
  (ref) => ref.watch(databaseProvider).pastCakes(),
);

final cakePhotoProvider = FutureProvider.family<Uint8List, String>(
  (ref, name) => ref.watch(photoStoreProvider).read(name),
);

final cakeActionsProvider = Provider<CakeActions>(CakeActions.new);

class CakeActions {
  CakeActions(this._ref);

  final Ref _ref;

  PosDatabase get _db => _ref.read(databaseProvider);
  DateTime get _now => _ref.read(clockProvider)();

  Future<void> save(
    CakeOrder cake, {
    Uint8List? photo,
    bool isNew = false,
  }) async {
    var name = cake.photo;
    final before = isNew ? null : await _db.cake(cake.id);
    if (photo != null) {
      name = await _ref.read(photoStoreProvider).save('cake-${cake.id}', photo);
    }
    await _db.saveCake(_with(cake, photo: name));
    final old = before?.photo;
    if (old != null && old != name) {
      await _ref.read(photoStoreProvider).delete(old);
    }
    if (isNew) {
      await _log(
        AuditAction.cakeOrdered,
        'For ${formatDay(cake.pickupAt)}: ${cake.details}',
        amount: cake.price,
      );
    }
    refreshAfterOrderChange(_ref);
  }

  Future<void> setReady(CakeOrder cake, bool ready) async {
    await _db.saveCake(_with(cake, ready: ready));
    refreshAfterOrderChange(_ref);
  }

  /// Takes a deposit of [amount] as it was [paid].
  Future<void> addDeposit(
    CakeOrder cake,
    Money amount,
    PaymentResult paid,
  ) async {
    await _db.addCakeDeposit(
      cake,
      _ref
          .read(customerActionsProvider)
          .received(cake.heldId ?? newId(), amount, paid),
    );
    await _log(
      AuditAction.moneyHeld,
      'Cake deposit, by ${paid.method.name}',
      amount: amount,
    );
    refreshAfterOrderChange(_ref);
  }

  /// What is left of the deposit, to pay with.
  Future<HeldAccount?> deposit(CakeOrder cake) async =>
      cake.heldId == null ? null : _db.heldAccount(cake.heldId!);

  /// Hands over the cake: makes the order, paid with the deposit and
  /// [result].
  Future<Sale> pickUp(CakeOrder cake, PaymentResult result) =>
      _sell(cake, cake.line(), result);

  /// Cancels, giving the deposit up to nobody: the caller has dealt with
  /// it, or there was none.
  Future<void> cancel(CakeOrder cake, String reason) async {
    await _db.cancelCake(cake.id, _now);
    await _log(AuditAction.cakeCancelled, reason, amount: cake.price);
    refreshAfterOrderChange(_ref);
  }

  /// The café keeps the deposit: it becomes a sale.
  Future<void> keepDeposit(CakeOrder cake) async {
    final account = await deposit(cake);
    if (account == null || account.balance.isZero) return;
    await _sell(
      cake,
      cake.line(keptDeposit: account.balance),
      PaymentResult(
        method: PaymentMethod.cash,
        received: Money.zero,
        held: [(account: account, amount: account.balance)],
      ),
    );
  }

  /// Turns the deposit into a gift voucher and returns its code.
  Future<String> toVoucher(CakeOrder cake) async {
    var code = newVoucherCode();
    while (await _db.voucherByCode(code) != null) {
      code = newVoucherCode();
    }
    await _db.depositToVoucher(cake.heldId!, code);
    refreshAfterOrderChange(_ref);
    return code;
  }

  Future<Sale> _sell(
    CakeOrder cake,
    OrderLine line,
    PaymentResult result,
  ) async => _ref
      .read(checkoutProvider)
      .sell(
        CartState(
          lines: [line],
          customerName: cake.name,
          customerId: cake.customerId,
          type: OrderType.pickUp,
          vatStatus: (await _ref.read(cafeSettingsProvider.future)).vatStatus,
        ),
        result,
        // Whatever is being built at the register stays there.
        finishesDraft: false,
      );

  static CakeOrder _with(CakeOrder c, {String? photo, bool? ready}) =>
      CakeOrder(
        id: c.id,
        createdAt: c.createdAt,
        name: c.name,
        customerId: c.customerId,
        phone: c.phone,
        pickupAt: c.pickupAt,
        details: c.details,
        dedication: c.dedication,
        price: c.price,
        photo: photo ?? c.photo,
        isReady: ready ?? c.isReady,
        heldId: c.heldId,
        cancelledAt: c.cancelledAt,
      );

  Future<void> _log(AuditAction action, String detail, {Money? amount}) =>
      _ref.read(auditProvider).record(action, detail, amount: amount);
}
