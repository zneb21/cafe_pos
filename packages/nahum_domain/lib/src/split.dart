import 'money.dart';
import 'order.dart';

/// Splitting a bill: each person's share, and the share of chosen items.

/// [total] split among [people], largest shares first, adding up exactly:
/// ₱100 among 3 is ₱33.34, ₱33.33, ₱33.33.
List<Money> splitEqually(Money total, int people) {
  if (people <= 0) throw ArgumentError.value(people, 'people');
  final base = total.centavos ~/ people;
  final extra = total.centavos % people;
  return [for (var i = 0; i < people; i++) Money(base + (i < extra ? 1 : 0))];
}

/// What the lines at [lineIndexes] cost after the order's discount: their
/// menu price scaled by total ÷ subtotal, so shares add up to the total.
Money itemsShare(Order order, Iterable<int> lineIndexes) {
  final picked = Money.sum(
    lineIndexes.toSet().map((i) => order.lines[i].total),
  );
  if (order.subtotal.isZero) return Money.zero;
  return picked.scale(order.total.centavos, order.subtotal.centavos);
}
