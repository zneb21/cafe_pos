import 'dart:typed_data';

import 'package:nahum_domain/nahum_domain.dart';

/// What the cashier entered on the payment sheet.
final class PaymentResult {
  const PaymentResult({
    required this.method,
    required this.received,
    this.reference,
    this.photo,
    this.held = const [],
  });

  final PaymentMethod method;

  /// Cash handed over, or the amount sent for any other method.
  final Money received;

  /// Optional reference number from the customer's receipt.
  final String? reference;

  /// Optional photo of the customer's receipt.
  final Uint8List? photo;

  /// Vouchers, store credit or a deposit used first. [method] pays only
  /// what they leave.
  final List<({HeldAccount account, Money amount})> held;

  Money get heldTotal => Money.sum(held.map((h) => h.amount));
}

/// Suggested cash amounts for a bill: the exact amount, then the next
/// round ₱50/₱100/₱500/₱1000 above it, without duplicates.
List<Money> quickCashAmounts(Money due) {
  if (due <= Money.zero) return const [];
  final amounts = <Money>[due];
  for (final step in const [50, 100, 500, 1000]) {
    final stepC = step * 100;
    final rounded = Money(((due.centavos + stepC - 1) ~/ stepC) * stepC);
    if (!amounts.contains(rounded)) amounts.add(rounded);
  }
  return amounts.take(4).toList();
}
