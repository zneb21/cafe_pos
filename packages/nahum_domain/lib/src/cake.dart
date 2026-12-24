import 'menu.dart';
import 'money.dart';
import 'order_line.dart';

/// A cake made to order. Its deposit is held money until pick-up, when an
/// order is made and the deposit pays part of it.
final class CakeOrder {
  const CakeOrder({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.pickupAt,
    required this.details,
    required this.price,
    this.customerId,
    this.phone,
    this.dedication,
    this.photo,
    this.isReady = false,
    this.heldId,
    this.orderId,
    this.cancelledAt,
    this.deposit = Money.zero,
  });

  final String id;
  final DateTime createdAt;

  /// Who it is for.
  final String name;
  final String? customerId;
  final String? phone;
  final DateTime pickupAt;

  /// Flavour, size, colours.
  final String details;

  /// The words written on it.
  final String? dedication;
  final Money price;

  /// A picture the customer showed, as a file in the photo store.
  final String? photo;
  final bool isReady;

  /// Where the deposit is kept.
  final String? heldId;

  /// The order made when it was picked up.
  final String? orderId;
  final DateTime? cancelledAt;

  /// What is left of the deposit.
  final Money deposit;

  bool get isOpen => orderId == null && cancelledAt == null;

  /// What to collect at pick-up.
  Money get toPay => deposit >= price ? Money.zero : price - deposit;

  /// Every cake shares one item, so reports show them together; the
  /// variant says which cake it was.
  static const itemId = 'custom-cake';
  static const categoryId = 'cakes';

  /// The line on the order made at pick-up, or for a deposit that is kept.
  OrderLine line({Money? keptDeposit}) {
    final what = keptDeposit == null ? 'Custom cake' : 'Cake deposit kept';
    final variant = Variant(id: id, name: what, price: keptDeposit ?? price);
    return OrderLine(
      item: MenuItem(
        id: itemId,
        name: what,
        categoryId: categoryId,
        station: Station.pastry,
        variants: [variant],
      ),
      variant: variant,
      note: details,
    );
  }
}
