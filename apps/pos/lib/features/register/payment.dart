import 'package:nahum_domain/nahum_domain.dart';

enum TenderType {
  cash('Cash'),
  gcash('GCash'),
  maya('Maya'),
  card('Card');

  const TenderType(this.label);
  final String label;

  bool get needsReference => this != TenderType.cash;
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
