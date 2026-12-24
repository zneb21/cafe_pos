part of 'database.dart';

/// Regulars, what they owe, and their stamps.
extension CustomerRecords on PosDatabase {
  /// Everyone, by name, with what the café keeps count of.
  Future<List<CustomerCard>> customerCards({String? id}) async {
    final rows =
        await customSelect(
          'SELECT c.*, '
          '(SELECT COALESCE(SUM(o.total - (SELECT COALESCE(SUM(p.amount), 0) '
          'FROM payments p WHERE p.order_id = o.id)), 0) FROM orders o '
          'WHERE o.customer_id = c.id AND o.void_reason IS NULL '
          'AND o.pay_later IS NOT NULL) AS owed, '
          '(SELECT COALESCE(SUM(s.earned - s.spent), 0) FROM stamps s '
          'WHERE s.customer_id = c.id) AS stamps, '
          '(SELECT COALESCE(SUM($_heldLeft), 0) FROM held_accounts h '
          "WHERE h.customer_id = c.id AND h.kind = 'credit') AS credit, "
          '(SELECT COUNT(*) FROM orders o WHERE o.customer_id = c.id '
          'AND o.void_reason IS NULL) AS visits, '
          '(SELECT MAX(o.created_at) FROM orders o WHERE o.customer_id = c.id '
          'AND o.void_reason IS NULL) AS last_visit, '
          '(SELECT MAX(o.created_at) FROM orders o '
          'JOIN order_discounts d ON d.order_id = o.id '
          'WHERE o.customer_id = c.id AND o.void_reason IS NULL '
          "AND d.manual_kind = 'birthday') AS last_treat "
          'FROM customers c ${id == null ? '' : 'WHERE c.id = ?1 '}'
          'ORDER BY c.name COLLATE NOCASE',
          variables: [if (id != null) Variable(id)],
        ).get();
    DateTime? date(QueryRow r, String column) =>
        r.read<String?>(column) == null
            ? null
            : r.read<DateTime>(column).toLocal();
    return [
      for (final r in rows)
        CustomerCard(
          customer: _customer(customers.map(r.data)),
          owed: Money(r.read<int>('owed')),
          stamps: r.read<int>('stamps'),
          credit: Money(r.read<int>('credit')),
          visits: r.read<int>('visits'),
          lastVisit: date(r, 'last_visit'),
          lastTreat: date(r, 'last_treat'),
        ),
    ];
  }

  Future<CustomerCard?> customerCard(String id) async =>
      (await customerCards(id: id)).firstOrNull;

  static Customer _customer(CustomerRow r) => Customer(
    id: r.id,
    name: r.name,
    agreedAt: r.agreedAt.toLocal(),
    phone: r.phone,
    allergies: r.allergies,
    note: r.note,
    birthday: r.birthday == null ? null : Birthday.parse(r.birthday!),
    canCharge: r.canCharge,
    creditLimit: r.creditLimit == null ? null : Money(r.creditLimit!),
  );

  /// Adds or changes a customer. A new name also goes on their unpaid
  /// orders, so the Unpaid list stays under one name.
  Future<void> saveCustomer(Customer c) => transaction(() async {
    await into(customers).insertOnConflictUpdate(
      CustomersCompanion.insert(
        id: c.id,
        name: c.name,
        agreedAt: c.agreedAt,
        phone: Value(c.phone),
        allergies: Value(c.allergies),
        note: Value(c.note),
        birthday: Value(c.birthday?.toString()),
        canCharge: Value(c.canCharge),
        creditLimit: Value(c.creditLimit?.centavos),
      ),
    );
    await (update(orders)..where(
      (o) => o.customerId.equals(c.id) & _owed(o),
    )).write(OrdersCompanion(customerName: Value(c.name)));
    await (update(heldAccounts)..where(
      (h) => h.customerId.equals(c.id),
    )).write(HeldAccountsCompanion(name: Value(c.name)));
  });

  /// A customer's orders, newest first.
  Future<List<Order>> ordersOfCustomer(String id, {int limit = 20}) async {
    final ids =
        await (selectOnly(orders)
              ..addColumns([orders.id])
              ..where(orders.customerId.equals(id))
              ..orderBy([OrderingTerm.desc(orders.createdAt)])
              ..limit(limit))
            .map((r) => r.read(orders.id)!)
            .get();
    if (ids.isEmpty) return const [];
    return _load(
      (o) => o.id.isIn(ids),
      orderBy: (o) => OrderingTerm.desc(o.createdAt),
    );
  }

  /// Takes a person out of the records when they ask. Sales stay, without
  /// a name; the ID on a senior or PWD discount stays too, because the BIR
  /// requires it. Refused while money is owed either way.
  Future<void> forgetCustomer(String id) => transaction(() async {
    final card = await customerCard(id);
    if (card == null) return;
    if (!card.owed.isZero) {
      throw StateError('${card.owed.format()} is still owed.');
    }
    if (!card.credit.isZero) {
      throw StateError('${card.credit.format()} of store credit is not used.');
    }
    final waiting = [
      for (final c in await openCakes())
        if (c.customerId == id) c,
    ];
    if (waiting.isNotEmpty) {
      throw StateError('They have a cake on order.');
    }
    final lent = [
      for (final l in await booksOut())
        if (l.customerId == id) l,
    ];
    if (lent.isNotEmpty) throw StateError('They still have a book.');
    await (update(cakes)..where((c) => c.customerId.equals(id))).write(
      const CakesCompanion(
        name: Value('Former customer'),
        customerId: Value(null),
        phone: Value(null),
        dedication: Value(null),
      ),
    );
    await (update(bookLoans)..where((l) => l.customerId.equals(id))).write(
      const BookLoansCompanion(
        borrower: Value('Former customer'),
        customerId: Value(null),
      ),
    );
    // A pay-later order cannot be without a name, nor an account without
    // a customer.
    await customStatement(
      "UPDATE orders SET customer_name = CASE WHEN pay_later IS NULL THEN NULL "
      "ELSE 'Former customer' END, customer_id = NULL, "
      "pay_later = CASE WHEN pay_later IS NULL THEN NULL ELSE 'tab' END "
      "WHERE customer_id = ?",
      [id],
    );
    await (update(heldAccounts)..where((h) => h.customerId.equals(id))).write(
      const HeldAccountsCompanion(
        name: Value('Former customer'),
        customerId: Value(null),
      ),
    );
    await (delete(stamps)..where((s) => s.customerId.equals(id))).go();
    await (delete(customers)..where((c) => c.id.equals(id))).go();
  });

  /// Adds or takes off stamps by hand, like moving over a paper card.
  Future<void> changeStamps(
    String customerId,
    int by, {
    required String reason,
    required DateTime at,
  }) => into(stamps).insert(
    StampsCompanion.insert(
      customerId: customerId,
      at: at,
      earned: Value(by > 0 ? by : 0),
      spent: Value(by < 0 ? -by : 0),
      reason: Value(reason),
    ),
  );

  /// Keeps [order]'s stamps in step with it. Called inside [saveOrder], and
  /// safe to repeat: an order has one row, set to what it is worth now.
  Future<void> _stampsFor(Order order) async {
    final row =
        await (select(stamps)
          ..where((s) => s.orderId.equals(order.id))).getSingleOrNull();
    final customer = order.customerId;
    if (customer == null) {
      if (row != null) {
        await (delete(stamps)..where((s) => s.id.equals(row.id))).go();
      }
      return;
    }
    final needed = (await cafeSettings()).stampsNeeded;
    final free = switch (order.discount) {
      ManualDiscount(kind: ManualDiscountKind.stampCard) => !order.isVoided,
      _ => false,
    };
    // A full card costs what it did that day, even if the rule changes.
    final spent =
        !free
            ? 0
            : (row?.spent ?? 0) > 0
            ? row!.spent
            : needed;
    final earned =
        row != null && row.earned > 0 && order.isSettled
            ? row.earned
            : needed == 0
            ? 0
            : stampsEarned(order);
    if (row == null) {
      if (earned == 0 && spent == 0) return;
      await into(stamps).insert(
        StampsCompanion.insert(
          customerId: customer,
          orderId: Value(order.id),
          at: order.createdAt,
          earned: Value(earned),
          spent: Value(spent),
        ),
      );
    } else {
      await (update(stamps)..where((s) => s.id.equals(row.id))).write(
        StampsCompanion(
          customerId: Value(customer),
          earned: Value(earned),
          spent: Value(spent),
        ),
      );
    }
  }
}
