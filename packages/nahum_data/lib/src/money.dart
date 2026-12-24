part of 'database.dart';

/// Cash, refunds, expenses, and what they add up to.
extension MoneyRecords on PosDatabase {
  Future<void> addCashMovement(CashMovement m) => into(cashMovements).insert(
    CashMovementsCompanion.insert(
      kind: m.kind.name,
      amount: m.amount.centavos,
      at: m.at,
      reason: m.reason,
    ),
  );

  Future<void> addRefund(Refund r) => into(refunds).insert(
    RefundsCompanion.insert(
      orderId: r.orderId,
      methodId: r.method.id,
      methodName: r.method.name,
      methodKind: r.method.kind.name,
      amount: r.amount.centavos,
      at: r.at,
      reason: r.reason,
      staffId: Value(r.staffId),
    ),
  );

  Future<void> addExpense(Expense e) => into(expenses).insert(
    ExpensesCompanion.insert(
      id: e.id,
      at: e.at,
      category: e.category.name,
      description: e.description,
      amount: e.amount.centavos,
      fromDrawer: e.fromDrawer,
      staffId: Value(e.staffId),
    ),
  );

  Future<void> removeExpense(String id) =>
      (delete(expenses)..where((e) => e.id.equals(id))).go();

  /// Expenses from [start] (inclusive) to [end] (exclusive), newest first.
  Future<List<Expense>> expensesBetween(DateTime start, DateTime end) async {
    final rows =
        await (select(expenses)
              ..where(
                (e) =>
                    e.at.isBiggerOrEqualValue(start) &
                    e.at.isSmallerThanValue(end),
              )
              ..orderBy([
                (e) => OrderingTerm(expression: e.at, mode: OrderingMode.desc),
              ]))
            .get();
    final stocked =
        await (selectOnly(deliveries)
              ..addColumns([deliveries.expenseId])
              ..where(deliveries.expenseId.isNotNull()))
            .map((r) => r.read(deliveries.expenseId)!)
            .get();
    final forStock = stocked.toSet();
    return [
      for (final r in rows)
        Expense(
          id: r.id,
          at: r.at,
          category: ExpenseCategory.values.byName(r.category),
          description: r.description,
          amount: Money(r.amount),
          fromDrawer: r.fromDrawer,
          staffId: r.staffId,
          forStock: forStock.contains(r.id),
        ),
    ];
  }

  /// Cash in, pay-outs and safe drops, oldest first.
  Future<List<CashMovement>> cashMovementsBetween(
    DateTime start,
    DateTime end,
  ) async => [
    for (final m
        in await (select(cashMovements)
              ..where((m) => m.at.isBetweenValues(start, end))
              ..orderBy([(m) => OrderingTerm(expression: m.at)]))
            .get())
      CashMovement(
        kind: CashMovementKind.values.byName(m.kind),
        amount: Money(m.amount),
        at: m.at,
        reason: m.reason,
      ),
  ];

  /// Money given back, whenever the order was made, oldest first.
  Future<List<Refund>> refundsBetween(DateTime start, DateTime end) async => [
    for (final r
        in await (select(refunds)
              ..where((r) => r.at.isBetweenValues(start, end))
              ..orderBy([(r) => OrderingTerm(expression: r.at)]))
            .get())
      Refund(
        orderId: r.orderId,
        method: PaymentMethod(
          id: r.methodId,
          name: r.methodName,
          kind: PaymentKind.values.byName(r.methodKind),
        ),
        amount: Money(r.amount),
        at: r.at,
        reason: r.reason,
        staffId: r.staffId,
      ),
  ];

  /// "Where is the money?" for one business day, straight from the saved
  /// payments, cash movements and refunds.
  Future<MoneySummary> moneySummary(DateTime date) async {
    final start = businessDay.startOf(date);
    final end = businessDay.endOf(date);
    final dayRow = await day(date);

    // Orders made today, orders paid today, and anything still owed.
    final relevant = await _load(
      (o) =>
          o.businessDate.equals(PosDatabase.dateKey(date)) |
          o.id.isInQuery(
            selectOnly(payments)
              ..addColumns([payments.orderId])
              ..where(payments.at.isBetweenValues(start, end)),
          ) |
          (_owed(o, until: end) & o.createdAt.isSmallerThanValue(end)),
    );

    return MoneySummary.compute(
      start: start,
      end: end,
      float: Money(dayRow?.float ?? 0),
      orders: relevant,
      movements: await cashMovementsBetween(start, end),
      refunds: await refundsBetween(start, end),
      expenses: await expensesBetween(start, end),
      heldMoves: await heldMovesBetween(start, end),
      held: await heldAt(end),
    );
  }

  /// Sales, mix, discounts and expenses for business days [from] to [to].
  /// Added up by the database, so a year takes well under a second; the
  /// result is the same as [SalesReport.compute] over the same orders.
  Future<SalesReport> report(DateTime from, DateTime to) async {
    final start = businessDay.startOf(from);
    final end = businessDay.endOf(to);
    final days = [
      Variable(PosDatabase.dateKey(from)),
      Variable(PosDatabase.dateKey(to)),
    ];
    const sold = 'o.business_date BETWEEN ?1 AND ?2 AND o.void_reason IS NULL';
    Future<List<QueryRow>> sum(String sql) =>
        customSelect(sql, variables: days).get();
    Money money(QueryRow r, String column) => Money(r.read<int?>(column) ?? 0);

    final r = SalesReport.between(start, end);

    // Days, hours and staff all come from one pass over the orders.
    for (final row in await sum(
      'SELECT o.business_date AS day, '
      // Stored as "2026-12-11T21:05:00.000 +08:00": the café's own hour.
      'CAST(SUBSTR(o.created_at, 12, 2) AS INTEGER) AS hour, o.staff_id AS staff, COUNT(*) AS n, '
      'SUM(o.total) AS total, SUM(o.gross) AS gross, SUM(o.vat) AS vat '
      'FROM orders o WHERE $sold GROUP BY day, hour, staff',
    )) {
      final total = money(row, 'total');
      final n = row.read<int>('n');
      r
        ..orderCount += n
        ..sales += total
        ..grossSales += money(row, 'gross')
        ..vatAmount += money(row, 'vat');
      final day = DateTime.parse(row.read<String>('day'));
      r.byDay[day] = (r.byDay[day] ?? Money.zero) + total;
      final hour = row.read<int>('hour');
      r.byHour[hour] = (r.byHour[hour] ?? Money.zero) + total;
      r.addWeekHour(day, hour, total);
      if (row.read<String?>('staff') case final staff?) {
        final s = r.byStaff[staff];
        r.byStaff[staff] = (
          orders: (s?.orders ?? 0) + n,
          sales: (s?.sales ?? Money.zero) + total,
        );
      }
    }

    for (final row in await sum(
      'SELECT COUNT(*) AS n, SUM(o.total) AS total FROM orders o WHERE '
      'o.business_date BETWEEN ?1 AND ?2 AND o.void_reason IS NOT NULL',
    )) {
      r
        ..voidCount = row.read<int>('n')
        ..voided = money(row, 'total');
    }

    r.writtenOff = Money(
      (await customSelect(
            'SELECT COALESCE(SUM(p.amount), 0) AS n FROM payments p '
            'JOIN orders o ON o.id = p.order_id WHERE o.void_reason IS NULL '
            "AND p.method_id = 'written-off' "
            'AND JULIANDAY(p.at) >= JULIANDAY(?1) '
            'AND JULIANDAY(p.at) < JULIANDAY(?2)',
            variables: [
              Variable(start.toUtc().toIso8601String()),
              Variable(end.toUtc().toIso8601String()),
            ],
          ).getSingle())
          .read<int>('n'),
    );

    var paid = Money.zero;
    for (final row in await sum(
      'SELECT p.method_name AS name, SUM(p.amount) AS paid FROM orders o '
      'JOIN payments p ON p.order_id = o.id WHERE $sold '
      'GROUP BY p.method_name',
    )) {
      paid += r.byMethod[row.read<String>('name')] = money(row, 'paid');
    }
    r.unpaid = r.sales - paid;

    // MAX(l.id) makes SQLite take the name from the latest sale.
    for (final row in await sum(
      'SELECT l.item_id AS id, l.item_name AS name, l.category_id AS cat, '
      'l.station AS station, MAX(l.id), SUM(l.quantity) AS n, '
      'SUM(l.net) AS net, SUM(l.cost) AS cost, '
      'SUM(CASE WHEN l.cost IS NULL THEN 0 ELSE l.quantity END) AS costed, '
      // Without its share of the VAT, rounded half up like Money.scale.
      'SUM(CASE WHEN l.cost IS NULL OR o.total = 0 THEN 0 ELSE '
      '(2 * l.net * (o.total - o.vat) + o.total) / (2 * o.total) END) '
      'AS costed_net, '
      'SUM(CASE WHEN l.cost IS NULL THEN l.net ELSE 0 END) AS unknown '
      'FROM orders o JOIN order_lines l '
      'ON l.order_id = o.id WHERE $sold '
      'GROUP BY l.item_id, l.category_id, l.station',
    )) {
      final id = row.read<String>('id');
      final category = row.read<String>('cat');
      final n = row.read<int>('n');
      final net = money(row, 'net');
      r.items.putIfAbsent(
          id,
          () => ItemSales(id, row.read<String>('name'), category),
        )
        ..quantity += n
        ..sales += net
        ..costedQuantity += row.read<int>('costed')
        ..costedSales += money(row, 'costed_net')
        ..cost += money(row, 'cost');
      r
        ..costOfGoods += money(row, 'cost')
        ..salesWithoutCost += money(row, 'unknown');
      r.byCategory[category] = (r.byCategory[category] ?? Money.zero) + net;
      if (row.read<String>('station') == Station.bar.name) r.barItems += n;
    }
    for (final row in await sum(
      'SELECT SUM(value) AS value FROM stock_movements '
      "WHERE business_date BETWEEN ?1 AND ?2 AND kind = 'waste'",
    )) {
      r.wasted = -money(row, 'value');
    }
    for (final row in await sum(
      'SELECT m.name AS name, SUM(l.quantity) AS n FROM orders o '
      'JOIN order_lines l ON l.order_id = o.id '
      'JOIN line_modifiers m ON m.line_id = l.id WHERE $sold '
      'GROUP BY m.name',
    )) {
      r.addOns[row.read<String>('name')] = row.read<int>('n');
    }

    final discounted = await _load(
      (o) =>
          o.businessDate.isBetweenValues(
            PosDatabase.dateKey(from),
            PosDatabase.dateKey(to),
          ) &
          o.voidReason.isNull() &
          o.id.isInQuery(
            selectOnly(orderDiscounts)..addColumns([orderDiscounts.orderId]),
          ),
      orderBy: (o) => OrderingTerm(expression: o.createdAt),
    );
    discounted.forEach(r.addDiscount);

    // A voided order is already out of sales, whichever day it was made;
    // its refunds must not come off a second time.
    final refunded = refunds.amount.sum();
    r.refunded = Money(
      await (selectOnly(refunds)
                ..addColumns([refunded])
                ..where(
                  refunds.at.isBiggerOrEqualValue(start) &
                      refunds.at.isSmallerThanValue(end) &
                      refunds.orderId.isInQuery(
                        selectOnly(orders)
                          ..addColumns([orders.id])
                          ..where(orders.voidReason.isNull()),
                      ),
                ))
              .map((row) => row.read(refunded))
              .getSingle() ??
          0,
    );
    (await expensesBetween(start, end)).forEach(r.addExpense);
    return r;
  }
}
