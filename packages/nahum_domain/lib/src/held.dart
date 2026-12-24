import 'dart:math';

import 'money.dart';
import 'payment.dart';

/// Money the café already has but has not earned yet. It becomes a sale
/// only when it pays for an order.
enum HeldKind {
  voucher('Gift voucher'),
  credit('Store credit'),
  deposit('Deposit');

  const HeldKind(this.label);
  final String label;
}

/// One voucher, one customer's store credit, or one deposit.
///
/// Its balance is never stored: it is what was received, less what the
/// orders it paid for took, so the two can never disagree. Vouchers have no
/// expiry date: the Gift Check Act (RA 10962) does not allow one.
final class HeldAccount {
  const HeldAccount({
    required this.id,
    required this.kind,
    required this.name,
    required this.createdAt,
    this.code,
    this.customerId,
    this.balance = Money.zero,
  });

  final String id;
  final HeldKind kind;

  /// Who or what it is for.
  final String name;

  /// Written on the voucher.
  final String? code;
  final String? customerId;
  final DateTime createdAt;
  final Money balance;

  /// Paying an order from this money.
  PaymentMethod get method => PaymentMethod(
    id: methodId(id),
    name: kind.label,
    kind: PaymentKind.prepaid,
  );

  static String methodId(String heldId) => 'held:$heldId';
}

/// Money put in (more than zero) or given back (less than zero).
final class HeldMove {
  HeldMove({
    required this.id,
    required this.heldId,
    required this.at,
    required this.amount,
    required this.method,
    this.reference,
    this.reason,
    this.staffId,
    this.verified = false,
  }) {
    if (amount.isZero) throw ArgumentError.value(amount, 'amount', 'is zero');
  }

  final String id;
  final String heldId;
  final DateTime at;
  final Money amount;

  /// How the money came or went. [moved] when no money changed hands.
  final PaymentMethod method;
  final String? reference;
  final String? reason;
  final String? staffId;
  final bool verified;

  /// From one held account to another, or given by the café itself.
  static const moved = PaymentMethod(
    id: 'moved',
    name: 'No money moved',
    kind: PaymentKind.prepaid,
  );
}

/// A short code to write on a voucher, without letters that look alike.
String newVoucherCode([Random? random]) {
  const letters = 'ACDEFHJKLMNPRTUVWXY34679';
  final r = random ?? Random.secure();
  return [
    for (var i = 0; i < 6; i++) letters[r.nextInt(letters.length)],
  ].join();
}
