import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../common/format.dart';
import '../../data/ids.dart';
import '../../data/providers.dart';
import '../audit/audit.dart';
import '../order_refresh.dart';
import '../register/payment.dart';
import '../settings/settings_providers.dart';
import '../staff/staff_providers.dart';

/// Every regular, by name.
final customersProvider = FutureProvider<List<CustomerCard>>(
  (ref) => ref.watch(databaseProvider).customerCards(),
);

final customerCardProvider = FutureProvider.family<CustomerCard?, String>(
  (ref, id) => ref.watch(databaseProvider).customerCard(id),
);

/// A customer's latest orders, newest first.
final customerOrdersProvider = FutureProvider.family<List<Order>, String>(
  (ref, id) => ref.watch(databaseProvider).ordersOfCustomer(id),
);

/// Vouchers that still have something on them.
final vouchersProvider = FutureProvider<List<HeldAccount>>(
  (ref) => ref.watch(databaseProvider).heldAccountList(kind: HeldKind.voucher),
);

/// A customer's store credit, if they have any left.
final creditProvider = FutureProvider.family<HeldAccount?, String>(
  (ref, id) async =>
      (await ref
              .watch(databaseProvider)
              .heldAccountList(kind: HeldKind.credit, customerId: id))
          .firstOrNull,
);

final customerActionsProvider = Provider<CustomerActions>(CustomerActions.new);

/// Changes to regulars and to money held for later: saved, logged, and the
/// screens refreshed. The log never names a customer, so one who asks to be
/// removed is really gone.
class CustomerActions {
  CustomerActions(this._ref);

  final Ref _ref;

  DateTime get _now => _ref.read(clockProvider)();
  String? get _me => _ref.read(currentStaffProvider)?.id;

  Future<void> save(Customer c, {Customer? before}) async {
    await _ref.read(databaseProvider).saveCustomer(c);
    final account =
        (before?.canCharge ?? false) != c.canCharge ||
        before?.creditLimit != c.creditLimit;
    if (account) {
      await _log(
        AuditAction.accountChanged,
        !c.canCharge
            ? 'A customer can no longer charge to an account'
            : c.creditLimit == null
            ? 'A customer can charge to an account, with no limit'
            : 'A customer can charge to an account, up to '
                  '${c.creditLimit!.format()}',
      );
    }
    refreshAfterOrderChange(_ref);
  }

  Future<void> forget(String id) async {
    await _ref.read(databaseProvider).forgetCustomer(id);
    await _log(AuditAction.customerRemoved, 'Removed at their request');
    refreshAfterOrderChange(_ref);
  }

  /// One payment of [amount] for several orders, oldest first. Returns the
  /// change to give.
  Future<Money> settle(
    List<Order> orders,
    Money amount,
    PaymentResult result,
  ) async {
    final at = _now;
    var open = orders;
    final changed = <String, Order>{};
    void pay(
      Money part,
      PaymentMethod method,
      Money tendered,
      String? reference,
    ) {
      final paid = settleOldestFirst(
        open,
        amount: part,
        tendered: tendered,
        method: method,
        at: at,
        newId: newId,
        reference: reference,
        staffId: _me,
      );
      for (final o in paid) {
        changed[o.id] = o;
      }
      open = [for (final o in open) changed[o.id] ?? o];
    }

    for (final (:account, amount: part) in result.held) {
      pay(part, account.method, part, account.code);
    }
    final rest = amount - result.heldTotal;
    if (rest > Money.zero) {
      pay(rest, result.method, result.received, result.reference);
    }
    await _ref.read(databaseProvider).saveOrders(changed.values);
    refreshAfterOrderChange(_ref);
    return rest > Money.zero ? result.received - rest : Money.zero;
  }

  /// Gives up on [orders]. They stay in sales and count as a loss.
  Future<void> writeOff(List<Order> orders, String reason) async {
    final at = _now;
    await _ref.read(databaseProvider).saveOrders([
      for (final o in orders)
        o.writeOff(paymentId: newId(), reason: reason, at: at, staffId: _me),
    ]);
    for (final o in orders) {
      await _log(
        AuditAction.debtWrittenOff,
        'Order #${o.number} of ${formatDay(o.createdAt)}: $reason',
        orderId: o.id,
        amount: o.balance,
      );
    }
    refreshAfterOrderChange(_ref);
  }

  Future<void> changeStamps(String id, int by, String reason) async {
    await _ref
        .read(databaseProvider)
        .changeStamps(id, by, reason: reason, at: _now);
    await _log(
      AuditAction.stampsChanged,
      '${by > 0 ? 'Added $by' : 'Took off ${-by}'}: $reason',
    );
    refreshAfterOrderChange(_ref);
  }

  /// Sells a voucher and returns it, with the code to write on it.
  Future<HeldAccount> sellVoucher(
    String name,
    Money amount,
    PaymentResult paid,
  ) async {
    final db = _ref.read(databaseProvider);
    var code = newVoucherCode();
    while (await db.voucherByCode(code) != null) {
      code = newVoucherCode();
    }
    final voucher = HeldAccount(
      id: newId(),
      kind: HeldKind.voucher,
      name: name.trim(),
      code: code,
      createdAt: _now,
      balance: amount,
    );
    await db.openHeld(voucher, first: received(voucher.id, amount, paid));
    await _log(
      AuditAction.moneyHeld,
      'Gift voucher $code, by ${paid.method.name}',
      amount: amount,
    );
    refreshAfterOrderChange(_ref);
    return voucher;
  }

  /// Puts money the customer paid on their store credit. With no [paid] it
  /// is a gift from the café, with a [reason].
  Future<void> addCredit(
    Customer customer,
    Money amount, {
    PaymentResult? paid,
    String? reason,
  }) async {
    await _ref
        .read(databaseProvider)
        .addCredit(
          customer,
          paid == null
              ? HeldMove(
                  id: newId(),
                  heldId: newId(),
                  at: _now,
                  amount: amount,
                  method: HeldMove.moved,
                  reason: reason,
                  staffId: _me,
                )
              : received(newId(), amount, paid),
        );
    await _log(
      AuditAction.moneyHeld,
      paid == null
          ? 'Store credit, given: $reason'
          : 'Store credit, by ${paid.method.name}',
      amount: amount,
    );
    refreshAfterOrderChange(_ref);
  }

  /// Gives back what is left on [account], by [method].
  Future<void> giveBack(
    HeldAccount account,
    PaymentMethod method,
    String reason,
  ) async {
    await _ref
        .read(databaseProvider)
        .moveHeld(
          HeldMove(
            id: newId(),
            heldId: account.id,
            at: _now,
            amount: -account.balance,
            method: method,
            reason: reason,
            staffId: _me,
          ),
        );
    await _log(
      AuditAction.heldReturned,
      '${account.kind.label}, by ${method.name}: $reason',
      amount: account.balance,
    );
    refreshAfterOrderChange(_ref);
  }

  /// Money taken for later, as it was paid.
  HeldMove received(String heldId, Money amount, PaymentResult paid) =>
      HeldMove(
        id: newId(),
        heldId: heldId,
        at: _now,
        amount: amount,
        method: paid.method,
        reference: paid.reference,
        staffId: _me,
      );

  /// The message to send about what is owed.
  Future<String> reminder(List<Order> orders) async => reminderText(
    cafe: (await _ref.read(cafeSettingsProvider.future)).name,
    name: orders.first.customerName!,
    owed: Money.sum(orders.map((o) => o.balance)),
    days: {for (final o in orders) formatDay(o.createdAt)}.toList(),
  );

  /// Everything kept about one person, to hand over when they ask.
  Future<String> record(CustomerCard card) async {
    final c = card.customer;
    final orders = await _ref
        .read(databaseProvider)
        .ordersOfCustomer(c.id, limit: 100000);
    return [
      'What ${(await _ref.read(cafeSettingsProvider.future)).name} keeps '
          'about ${c.name}',
      '',
      'Agreed to be kept: ${_date(c.agreedAt)}',
      if (c.phone != null) 'Phone: ${c.phone}',
      if (c.birthday != null) 'Birthday (month-day): ${c.birthday}',
      if (c.allergies != null) 'Allergies: ${c.allergies}',
      if (c.note != null) 'Note: ${c.note}',
      'Stamps: ${card.stamps}',
      'Store credit: ${card.credit.format()}',
      'Still owed: ${card.owed.format()}',
      '',
      'Orders: ${orders.length}',
      for (final o in orders)
        [
          _date(o.createdAt),
          '#${o.number}',
          for (final l in o.lines)
            '${l.quantity} ${l.item.name} (${l.variant.name})',
          o.total.format(),
          if (o.isVoided) 'voided',
        ].join('  '),
    ].join('\r\n');
  }

  static String _date(DateTime t) =>
      '${t.year}-${'${t.month}'.padLeft(2, '0')}-${'${t.day}'.padLeft(2, '0')}';

  Future<void> _log(
    AuditAction action,
    String detail, {
    String? orderId,
    Money? amount,
  }) => _ref
      .read(auditProvider)
      .record(action, detail, orderId: orderId, amount: amount);
}
