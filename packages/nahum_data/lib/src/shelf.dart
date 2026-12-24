part of 'database.dart';

/// Beans, books and lending.
extension ShelfRecords on PosDatabase {
  /// What is on the shelf, by kind and name.
  Future<List<ShelfItem>> shelf({bool withHidden = false}) async {
    final rows =
        await customSelect(
          'SELECT s.*, '
          '(SELECT COALESCE(SUM(l.quantity), 0) FROM order_lines l '
          'JOIN orders o ON o.id = l.order_id '
          "WHERE l.item_id = '${ShelfItem.prefix}' || s.id "
          'AND o.void_reason IS NULL) AS sold, '
          '(SELECT COUNT(*) FROM book_loans b WHERE b.shelf_id = s.id '
          'AND b.returned_at IS NULL) AS lent '
          'FROM shelf_items s ${withHidden ? '' : 'WHERE s.hidden = 0 '}'
          'ORDER BY s.kind, s.name COLLATE NOCASE',
        ).get();
    return [
      for (final r in rows)
        () {
          final s = shelfItems.map(r.data);
          return ShelfItem(
            id: s.id,
            kind: ShelfKind.values.byName(s.kind),
            name: s.name,
            detail: s.detail,
            price: Money(s.price),
            cost: s.cost == null ? null : Money(s.cost!),
            roastedOn: s.roastedOn?.toLocal(),
            count: s.count,
            hidden: s.hidden,
            sold: r.read<int>('sold'),
            lent: r.read<int>('lent'),
          );
        }(),
    ];
  }

  Future<void> saveShelfItem(ShelfItem s) =>
      into(shelfItems).insertOnConflictUpdate(
        ShelfItemsCompanion.insert(
          id: s.id,
          kind: s.kind.name,
          name: s.name,
          detail: Value(s.detail),
          price: s.price.centavos,
          cost: Value(s.cost?.centavos),
          roastedOn: Value(s.roastedOn),
          count: Value(s.count),
          hidden: Value(s.hidden),
        ),
      );

  /// What [quantity] of a shelf item cost, or null if not known.
  Future<int?> _shelfCost(String id, int quantity) async {
    final row =
        await (select(shelfItems)
          ..where((s) => s.id.equals(id))).getSingleOrNull();
    return row?.cost == null ? null : row!.cost! * quantity;
  }

  /// Books out now, the one due first on top.
  Future<List<BookLoan>> booksOut() async {
    final rows =
        await (select(bookLoans).join([
                innerJoin(
                  shelfItems,
                  shelfItems.id.equalsExp(bookLoans.shelfId),
                ),
              ])
              ..where(bookLoans.returnedAt.isNull())
              ..orderBy([
                OrderingTerm(
                  expression: bookLoans.dueOn,
                  nulls: NullsOrder.last,
                ),
                OrderingTerm(expression: bookLoans.lentAt),
              ]))
            .get();
    return [
      for (final r in rows)
        () {
          final l = r.readTable(bookLoans);
          return BookLoan(
            id: l.id,
            shelfId: l.shelfId,
            bookName: r.readTable(shelfItems).name,
            borrower: l.borrower,
            customerId: l.customerId,
            lentAt: l.lentAt.toLocal(),
            dueOn: l.dueOn?.toLocal(),
            heldId: l.heldId,
          );
        }(),
    ];
  }

  /// Lends a book, with a [deposit] if one was left.
  Future<void> lendBook(BookLoan loan, {HeldMove? deposit}) =>
      transaction(() async {
        if (deposit != null) {
          await openHeld(
            HeldAccount(
              id: deposit.heldId,
              kind: HeldKind.deposit,
              name: loan.borrower,
              customerId: loan.customerId,
              createdAt: loan.lentAt,
            ),
            first: deposit,
          );
        }
        await into(bookLoans).insert(
          BookLoansCompanion.insert(
            id: loan.id,
            shelfId: loan.shelfId,
            borrower: loan.borrower,
            customerId: Value(loan.customerId),
            lentAt: loan.lentAt,
            dueOn: Value(loan.dueOn),
            heldId: Value(deposit?.heldId),
          ),
        );
      });

  Future<void> returnBook(String loanId, DateTime at) => (update(bookLoans)
    ..where(
      (l) => l.id.equals(loanId),
    )).write(BookLoansCompanion(returnedAt: Value(at)));
}
