import 'package:drift/drift.dart';
import 'package:nahum_domain/nahum_domain.dart';

import 'tables.dart';

part 'database.g.dart';

/// The café's on-device database. Nothing here talks to a network.
@DriftDatabase(
  tables: [
    Orders,
    OrderLines,
    LineModifiers,
    Payments,
    CashMovements,
    Refunds,
    BusinessDays,
  ],
)
class PosDatabase extends _$PosDatabase {
  PosDatabase(super.executor, {this.businessDay = const BusinessDay()});

  final BusinessDay businessDay;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  // ---------------------------------------------------------------- days

  /// Opens the business day with its starting cash. Opening twice keeps
  /// the first float.
  Future<void> openDay(DateTime date, Money float, {DateTime? at}) =>
      into(businessDays).insert(
        BusinessDaysCompanion.insert(
          date: dateKey(date),
          float: float.centavos,
          openedAt: at ?? DateTime.now(),
        ),
        mode: InsertMode.insertOrIgnore,
      );

  Future<BusinessDayRow?> day(DateTime date) =>
      (select(businessDays)
        ..where((d) => d.date.equals(dateKey(date)))).getSingleOrNull();

  Future<void> closeDay(
    DateTime date, {
    required Money counted,
    String? note,
    DateTime? at,
  }) async {
    final updated = await (update(businessDays)
      ..where((d) => d.date.equals(dateKey(date)))).write(
      BusinessDaysCompanion(
        closedAt: Value(at ?? DateTime.now()),
        countedCash: Value(counted.centavos),
        closingNote: Value(note),
      ),
    );
    if (updated == 0) {
      throw StateError('The day ${dateKey(date)} was never opened');
    }
  }

  // -------------------------------------------------------------- orders

  /// The next order number for the business day of [at], starting at 1.
  Future<int> nextOrderNumber(DateTime at) async {
    final key = dateKey(businessDay.dateOf(at));
    final max = orders.number.max();
    final row =
        await (selectOnly(orders)
              ..addColumns([max])
              ..where(orders.businessDate.equals(key)))
            .getSingle();
    return (row.read(max) ?? 0) + 1;
  }

  /// Saves the whole order (lines, modifiers and payments) in one
  /// transaction, replacing what was stored before.
  Future<void> saveOrder(Order order) => transaction(() async {
    await into(orders).insertOnConflictUpdate(
      OrdersCompanion.insert(
        id: order.id,
        number: order.number,
        businessDate: dateKey(businessDay.dateOf(order.createdAt)),
        createdAt: order.createdAt,
        customerName: Value(order.customerName),
        customerId: Value(order.customerId),
        payLater: Value(order.payLater?.name),
        voidReason: Value(order.voidReason),
      ),
    );

    await (delete(orderLines)..where((l) => l.orderId.equals(order.id))).go();
    for (final (i, line) in order.lines.indexed) {
      final lineId = await into(orderLines).insert(
        OrderLinesCompanion.insert(
          orderId: order.id,
          position: i,
          itemId: line.item.id,
          itemName: line.item.name,
          categoryId: line.item.categoryId,
          station: line.item.station.name,
          variantId: line.variant.id,
          variantName: line.variant.name,
          variantPrice: line.variant.price.centavos,
          quantity: line.quantity,
          note: Value(line.note),
        ),
      );
      for (final (j, m) in line.modifiers.indexed) {
        await into(lineModifiers).insert(
          LineModifiersCompanion.insert(
            lineId: lineId,
            position: j,
            modifierId: m.id,
            name: m.name,
            price: m.price.centavos,
          ),
        );
      }
    }

    for (final p in order.payments) {
      await into(payments).insertOnConflictUpdate(
        PaymentsCompanion.insert(
          id: p.id,
          orderId: order.id,
          methodId: p.method.id,
          methodName: p.method.name,
          methodKind: p.method.kind.name,
          feeBasisPoints: Value(p.method.feeBasisPoints),
          amount: p.amount.centavos,
          tendered: p.tendered.centavos,
          at: p.at,
          reference: Value(p.reference),
          staffId: Value(p.staffId),
          verified: Value(p.verified),
        ),
      );
    }
  });

  /// Ticks a payment's reference as checked in the wallet or bank app.
  Future<void> markPaymentVerified(String paymentId) => (update(payments)
    ..where(
      (p) => p.id.equals(paymentId),
    )).write(const PaymentsCompanion(verified: Value(true)));

  Future<Order?> order(String id) async {
    final list = await _load(select(orders)..where((o) => o.id.equals(id)));
    return list.isEmpty ? null : list.single;
  }

  /// Orders of one business day, in order of number.
  Future<List<Order>> ordersOn(DateTime date) => _load(
    select(orders)
      ..where((o) => o.businessDate.equals(dateKey(date)))
      ..orderBy([(o) => OrderingTerm(expression: o.number)]),
  );

  /// Every pay-later order that still has a balance, oldest first.
  Future<List<Order>> unpaidOrders() async {
    final saved = await _load(
      select(orders)
        ..where((o) => o.payLater.isNotNull() & o.voidReason.isNull())
        ..orderBy([(o) => OrderingTerm(expression: o.createdAt)]),
    );
    return [
      for (final o in saved)
        if (o.balance > Money.zero) o,
    ];
  }

  // --------------------------------------------------------- cash, refunds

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
    ),
  );

  // ----------------------------------------------------------------- money

  /// "Where is the money?" for one business day, straight from the saved
  /// payments, cash movements and refunds.
  Future<MoneySummary> moneySummary(DateTime date) async {
    final start = businessDay.startOf(date);
    final end = businessDay.endOf(date);
    final dayRow = await day(date);

    // Orders made today, orders paid today, and anything still owed.
    final paidTodayIds =
        await (selectOnly(payments, distinct: true)
              ..addColumns([payments.orderId])
              ..where(payments.at.isBetweenValues(start, end)))
            .map((r) => r.read(payments.orderId)!)
            .get();
    final relevant = await _load(
      select(orders)..where(
        (o) =>
            o.businessDate.equals(dateKey(date)) |
            o.id.isIn(paidTodayIds) |
            (o.payLater.isNotNull() &
                o.voidReason.isNull() &
                o.createdAt.isSmallerThanValue(end)),
      ),
    );

    final movementRows =
        await (select(cashMovements)
          ..where((m) => m.at.isBetweenValues(start, end))).get();
    final refundRows =
        await (select(refunds)
          ..where((r) => r.at.isBetweenValues(start, end))).get();

    return MoneySummary.compute(
      start: start,
      end: end,
      float: Money(dayRow?.float ?? 0),
      orders: relevant,
      movements: [
        for (final m in movementRows)
          CashMovement(
            kind: CashMovementKind.values.byName(m.kind),
            amount: Money(m.amount),
            at: m.at,
            reason: m.reason,
          ),
      ],
      refunds: [
        for (final r in refundRows)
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
          ),
      ],
    );
  }

  // --------------------------------------------------------------- loading

  Future<List<Order>> _load(
    SimpleSelectStatement<$OrdersTable, OrderRow> q,
  ) async {
    final rows = await q.get();
    if (rows.isEmpty) return const [];
    final ids = rows.map((r) => r.id).toList();

    final lineRows =
        await (select(orderLines)
              ..where((l) => l.orderId.isIn(ids))
              ..orderBy([(l) => OrderingTerm(expression: l.position)]))
            .get();
    final modRows =
        await (select(lineModifiers)
              ..where((m) => m.lineId.isIn(lineRows.map((l) => l.id)))
              ..orderBy([(m) => OrderingTerm(expression: m.position)]))
            .get();
    final payRows =
        await (select(payments)
              ..where((p) => p.orderId.isIn(ids))
              ..orderBy([(p) => OrderingTerm(expression: p.at)]))
            .get();

    final modsByLine = <int, List<Modifier>>{};
    for (final m in modRows) {
      modsByLine
          .putIfAbsent(m.lineId, () => [])
          .add(Modifier(id: m.modifierId, name: m.name, price: Money(m.price)));
    }
    final linesByOrder = <String, List<OrderLine>>{};
    for (final l in lineRows) {
      final variant = Variant(
        id: l.variantId,
        name: l.variantName,
        price: Money(l.variantPrice),
      );
      linesByOrder
          .putIfAbsent(l.orderId, () => [])
          .add(
            OrderLine(
              item: MenuItem(
                id: l.itemId,
                name: l.itemName,
                categoryId: l.categoryId,
                station: Station.values.byName(l.station),
                variants: [variant],
              ),
              variant: variant,
              modifiers: modsByLine[l.id] ?? const [],
              quantity: l.quantity,
              note: l.note,
            ),
          );
    }
    final paysByOrder = <String, List<Payment>>{};
    for (final p in payRows) {
      paysByOrder
          .putIfAbsent(p.orderId, () => [])
          .add(
            Payment(
              id: p.id,
              orderId: p.orderId,
              method: PaymentMethod(
                id: p.methodId,
                name: p.methodName,
                kind: PaymentKind.values.byName(p.methodKind),
                feeBasisPoints: p.feeBasisPoints,
              ),
              amount: Money(p.amount),
              tendered: Money(p.tendered),
              at: p.at,
              reference: p.reference,
              staffId: p.staffId,
              verified: p.verified,
            ),
          );
    }

    return [
      for (final r in rows)
        Order(
          id: r.id,
          number: r.number,
          createdAt: r.createdAt,
          lines: linesByOrder[r.id] ?? const [],
          customerName: r.customerName,
          customerId: r.customerId,
          payLater:
              r.payLater == null ? null : PayLater.values.byName(r.payLater!),
          payments: paysByOrder[r.id] ?? const [],
          voidReason: r.voidReason,
        ),
    ];
  }
}
