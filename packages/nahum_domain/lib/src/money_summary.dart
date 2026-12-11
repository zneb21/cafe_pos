import 'money.dart';
import 'order.dart';
import 'payment.dart';

/// Cash put into or taken out of the drawer, other than sales.
enum CashMovementKind {
  /// Cash added, e.g. more coins for change.
  cashIn,

  /// Cash paid out for something, e.g. buying ice or paying a supplier.
  payOut,

  /// Cash moved from the drawer to the safe or bank.
  safeDrop,
}

final class CashMovement {
  CashMovement({
    required this.kind,
    required this.amount,
    required this.at,
    required this.reason,
  }) {
    if (amount <= Money.zero) {
      throw ArgumentError.value(amount, 'amount', 'must be more than zero');
    }
  }

  final CashMovementKind kind;
  final Money amount;
  final DateTime at;
  final String reason;
}

/// Money given back to a customer.
final class Refund {
  Refund({
    required this.orderId,
    required this.method,
    required this.amount,
    required this.at,
    required this.reason,
  }) {
    if (amount <= Money.zero) {
      throw ArgumentError.value(amount, 'amount', 'must be more than zero');
    }
  }

  final String orderId;
  final PaymentMethod method;
  final Money amount;
  final DateTime at;
  final String reason;
}

/// Totals for one payment method.
final class MethodTotal {
  const MethodTotal({
    required this.method,
    required this.count,
    required this.amount,
    required this.refunded,
    required this.unchecked,
  });

  final PaymentMethod method;
  final int count;

  /// Received through this method.
  final Money amount;

  /// Given back through this method.
  final Money refunded;

  /// Payments with a reference not yet checked in the wallet or bank app.
  final int unchecked;

  Money get net => amount - refunded;
  Money get estimatedFee => method.estimatedFee(amount);
  Money get estimatedReceived => net - estimatedFee;
}

/// How the cash in the drawer should add up.
final class CashOnHand {
  const CashOnHand({
    required this.float,
    required this.cashSales,
    required this.cashIn,
    required this.payOuts,
    required this.safeDrops,
    required this.cashRefunds,
  });

  /// The starting cash.
  final Money float;

  /// Cash received for orders, after change was given.
  final Money cashSales;
  final Money cashIn;
  final Money payOuts;
  final Money safeDrops;
  final Money cashRefunds;

  /// What should be in the drawer right now.
  Money get expected =>
      float + cashSales + cashIn - payOuts - safeDrops - cashRefunds;

  /// Counted minus expected: positive is over, negative is short.
  Money difference(Money counted) => counted - expected;
}

/// "Where is the money?" for a period, usually one business day.
final class MoneySummary {
  const MoneySummary({
    required this.sales,
    required this.collected,
    required this.collectedFromEarlier,
    required this.newUnpaid,
    required this.outstanding,
    required this.byMethod,
    required this.cash,
  });

  /// Everything ordered in the period (not voided), paid or not.
  final Money sales;

  /// All money received in the period, whatever day the order was from.
  final Money collected;

  /// The part of [collected] that paid off orders from before the period.
  final Money collectedFromEarlier;

  /// What is still owed on orders made in the period.
  final Money newUnpaid;

  /// Everything still owed at the end of the period, from any day.
  final Money outstanding;

  /// Per payment method, in the order the methods were first used.
  final List<MethodTotal> byMethod;
  final CashOnHand cash;

  int get uncheckedReferences => byMethod.fold(0, (n, m) => n + m.unchecked);

  /// Builds the summary for [start] (inclusive) to [end] (exclusive).
  factory MoneySummary.compute({
    required DateTime start,
    required DateTime end,
    required Money float,
    required Iterable<Order> orders,
    Iterable<CashMovement> movements = const [],
    Iterable<Refund> refunds = const [],
  }) {
    bool inRange(DateTime t) => !t.isBefore(start) && t.isBefore(end);
    Money balanceAt(Order o, DateTime when) =>
        o.isVoided
            ? Money.zero
            : o.total -
                Money.sum(
                  o.payments
                      .where((p) => p.at.isBefore(when))
                      .map((p) => p.amount),
                );

    var sales = Money.zero;
    var newUnpaid = Money.zero;
    var outstanding = Money.zero;
    var collected = Money.zero;
    var fromEarlier = Money.zero;
    final counts = <String, int>{};
    final amounts = <String, Money>{};
    final unchecked = <String, int>{};
    final methods = <String, PaymentMethod>{};
    var cashSales = Money.zero;

    for (final order in orders) {
      final made = order.createdAt;
      if (!order.isVoided && made.isBefore(end)) {
        outstanding += balanceAt(order, end);
      }
      if (inRange(made) && !order.isVoided) {
        sales += order.total;
        newUnpaid += balanceAt(order, end);
      }
      for (final p in order.payments.where((p) => inRange(p.at))) {
        collected += p.amount;
        if (made.isBefore(start)) fromEarlier += p.amount;
        final id = p.method.id;
        methods.putIfAbsent(id, () => p.method);
        counts[id] = (counts[id] ?? 0) + 1;
        amounts[id] = (amounts[id] ?? Money.zero) + p.amount;
        if (p.method.kind.hasReference && !p.verified) {
          unchecked[id] = (unchecked[id] ?? 0) + 1;
        }
        if (p.method.kind == PaymentKind.cash) cashSales += p.amount;
      }
    }

    final refunded = <String, Money>{};
    var cashRefunds = Money.zero;
    for (final r in refunds.where((r) => inRange(r.at))) {
      methods.putIfAbsent(r.method.id, () => r.method);
      refunded[r.method.id] = (refunded[r.method.id] ?? Money.zero) + r.amount;
      if (r.method.kind == PaymentKind.cash) cashRefunds += r.amount;
    }

    Money moved(CashMovementKind kind) => Money.sum(
      movements
          .where((m) => m.kind == kind && inRange(m.at))
          .map((m) => m.amount),
    );

    return MoneySummary(
      sales: sales,
      collected: collected,
      collectedFromEarlier: fromEarlier,
      newUnpaid: newUnpaid,
      outstanding: outstanding,
      byMethod: [
        for (final entry in methods.entries)
          MethodTotal(
            method: entry.value,
            count: counts[entry.key] ?? 0,
            amount: amounts[entry.key] ?? Money.zero,
            refunded: refunded[entry.key] ?? Money.zero,
            unchecked: unchecked[entry.key] ?? 0,
          ),
      ],
      cash: CashOnHand(
        float: float,
        cashSales: cashSales,
        cashIn: moved(CashMovementKind.cashIn),
        payOuts: moved(CashMovementKind.payOut),
        safeDrops: moved(CashMovementKind.safeDrop),
        cashRefunds: cashRefunds,
      ),
    );
  }
}
