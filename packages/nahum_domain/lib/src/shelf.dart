import 'catalog.dart';
import 'menu.dart';
import 'money.dart';

enum ShelfKind {
  beans('Beans'),
  book('Book'),
  other('Other');

  const ShelfKind(this.label);
  final String label;
}

/// Something sold as it is, by the piece: a bag of beans, a book.
final class ShelfItem {
  const ShelfItem({
    required this.id,
    required this.kind,
    required this.name,
    required this.price,
    this.detail,
    this.cost,
    this.roastedOn,
    this.count = 0,
    this.sold = 0,
    this.lent = 0,
    this.hidden = false,
  });

  final String id;
  final ShelfKind kind;
  final String name;
  final Money price;

  /// The author of a book, or where the beans are from.
  final String? detail;

  /// What the café paid for one, if known.
  final Money? cost;
  final DateTime? roastedOn;

  /// How many were put on the shelf in all.
  final int count;

  /// Sold on orders that were not voided.
  final int sold;

  /// Out with a borrower now.
  final int lent;
  final bool hidden;

  int get left => count - sold - lent;

  /// Days since roasting.
  int? daysOld(DateTime today) =>
      roastedOn == null
          ? null
          : DateTime.utc(today.year, today.month, today.day)
              .difference(
                DateTime.utc(roastedOn!.year, roastedOn!.month, roastedOn!.day),
              )
              .inDays;

  static const categoryId = 'shelf';

  /// The menu item an order line keeps; its variant is this shelf item.
  static const prefix = 'shelf:';

  MenuItem get menuItem => MenuItem(
    id: '$prefix$id',
    name: name,
    categoryId: categoryId,
    station: Station.pastry,
    soldOut: left <= 0,
    variants: [Variant(id: id, name: kind.label, price: price)],
  );
}

/// The menu with what is on the shelf as its last category. Sold out things
/// stay visible, like the rest of the menu.
MenuCatalog withShelf(MenuCatalog menu, List<ShelfItem> shelf) {
  final items = [
    for (final s in shelf)
      if (!s.hidden) s.menuItem,
  ];
  if (items.isEmpty) return menu;
  final books = shelf.any((s) => !s.hidden && s.kind == ShelfKind.book);
  final beans = shelf.any((s) => !s.hidden && s.kind == ShelfKind.beans);
  return MenuCatalog(
    categories: [
      ...menu.categories,
      MenuCategory(
        id: ShelfItem.categoryId,
        name:
            books && beans
                ? 'Beans & books'
                : books
                ? 'Books'
                : beans
                ? 'Beans'
                : 'Shelf',
        station: Station.pastry,
        items: items,
      ),
    ],
    modifierGroups: menu.modifierGroups,
  );
}

/// A book out with a reader.
final class BookLoan {
  const BookLoan({
    required this.id,
    required this.shelfId,
    required this.bookName,
    required this.borrower,
    required this.lentAt,
    this.dueOn,
    this.customerId,
    this.heldId,
    this.returnedAt,
  });

  final String id;
  final String shelfId;
  final String bookName;
  final String borrower;
  final DateTime lentAt;
  final DateTime? dueOn;
  final String? customerId;

  /// The deposit left for it.
  final String? heldId;
  final DateTime? returnedAt;

  bool isLate(DateTime today) =>
      returnedAt == null && dueOn != null && dueOn!.isBefore(today);
}
