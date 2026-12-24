part of 'database.dart';

/// Opening and closing business days.
extension Days on PosDatabase {
  /// Opens the business day with its starting cash. Opening twice keeps
  /// the first float.
  Future<void> openDay(DateTime date, Money float, {DateTime? at}) =>
      into(businessDays).insert(
        BusinessDaysCompanion.insert(
          date: PosDatabase.dateKey(date),
          float: float.centavos,
          openedAt: at ?? DateTime.now(),
        ),
        mode: InsertMode.insertOrIgnore,
      );

  Future<BusinessDayRow?> day(DateTime date) =>
      (select(businessDays)..where(
        (d) => d.date.equals(PosDatabase.dateKey(date)),
      )).getSingleOrNull();

  Future<void> closeDay(
    DateTime date, {
    required Money counted,
    String? note,
    DateTime? at,
  }) async {
    final updated = await (update(businessDays)
      ..where((d) => d.date.equals(PosDatabase.dateKey(date)))).write(
      BusinessDaysCompanion(
        closedAt: Value(at ?? DateTime.now()),
        countedCash: Value(counted.centavos),
        closingNote: Value(note),
      ),
    );
    if (updated == 0) {
      throw StateError('The day ${PosDatabase.dateKey(date)} was never opened');
    }
  }

  /// Undoes a closing, for when more sales come in after closing.
  Future<void> reopenDay(DateTime date) =>
      (update(businessDays)
        ..where((d) => d.date.equals(PosDatabase.dateKey(date)))).write(
        const BusinessDaysCompanion(
          closedAt: Value(null),
          countedCash: Value(null),
          closingNote: Value(null),
        ),
      );

  /// Days before [date] that were opened but never closed, oldest first.
  Future<List<DateTime>> unclosedDaysBefore(DateTime date) async {
    final rows =
        await (select(businessDays)
              ..where(
                (d) =>
                    d.closedAt.isNull() &
                    d.date.isSmallerThanValue(PosDatabase.dateKey(date)),
              )
              ..orderBy([(d) => OrderingTerm(expression: d.date)]))
            .get();
    return [for (final r in rows) DateTime.parse(r.date)];
  }

  /// The last [limit] closed days, newest first, with what the drawer
  /// should have held beside what was counted.
  Future<List<CashCount>> cashCounts({int limit = 30}) async {
    final rows =
        await (select(businessDays)
              ..where((d) => d.closedAt.isNotNull() & d.countedCash.isNotNull())
              ..orderBy([(d) => OrderingTerm.desc(d.date)])
              ..limit(limit))
            .get();
    return [
      for (final r in rows)
        CashCount(
          day: DateTime.parse(r.date),
          expected: (await moneySummary(DateTime.parse(r.date))).cash.expected,
          counted: Money(r.countedCash!),
          note: r.closingNote,
        ),
    ];
  }

  /// Every day opened from [from] to [to], oldest first.
  Future<List<BusinessDayRow>> daysBetween(DateTime from, DateTime to) =>
      (select(businessDays)
            ..where(
              (d) => d.date.isBetweenValues(
                PosDatabase.dateKey(from),
                PosDatabase.dateKey(to),
              ),
            )
            ..orderBy([(d) => OrderingTerm(expression: d.date)]))
          .get();

  /// When the register was last used (an order made or a day opened), to
  /// notice a device clock that is wrong.
  Future<DateTime?> lastActivity() async {
    final made = orders.createdAt.max();
    final opened = businessDays.openedAt.max();
    final a =
        await (selectOnly(orders)
          ..addColumns([made])).map((r) => r.read(made)).getSingle();
    final b =
        await (selectOnly(businessDays)
          ..addColumns([opened])).map((r) => r.read(opened)).getSingle();
    if (a == null || b == null) return (a ?? b)?.toLocal();
    return (a.isAfter(b) ? a : b).toLocal();
  }

  /// The starting cash of the most recent day opened, to suggest next time.
  Future<Money?> lastFloat() async {
    final row =
        await (select(businessDays)
              ..orderBy([(d) => OrderingTerm.desc(d.date)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : Money(row.float);
  }

  /// Online payments of a business day not yet found in the wallet or bank
  /// app, oldest first.
  Future<List<UncheckedPayment>> uncheckedPayments(DateTime date) async {
    final q =
        select(
            payments,
          ).join([innerJoin(orders, orders.id.equalsExp(payments.orderId))])
          ..where(
            payments.at.isBetweenValues(
                  businessDay.startOf(date),
                  businessDay.endOf(date),
                ) &
                payments.verified.equals(false) &
                payments.methodKind.isIn([
                  for (final k in PaymentKind.values)
                    if (k.hasReference) k.name,
                ]),
          )
          ..orderBy([OrderingTerm.asc(payments.at)]);
    final list = [
      for (final r in await q.get())
        UncheckedPayment(
          paymentId: r.readTable(payments).id,
          what: 'Order #${r.readTable(orders).number}',
          methodName: r.readTable(payments).methodName,
          amount: Money(r.readTable(payments).amount),
          at: r.readTable(payments).at,
          reference: r.readTable(payments).reference,
        ),
      for (final m in await heldMovesBetween(
        businessDay.startOf(date),
        businessDay.endOf(date),
      ))
        if (!m.verified && !m.amount.isNegative && m.method.kind.hasReference)
          UncheckedPayment(
            paymentId: m.id,
            what: await _heldLabel(m.heldId),
            methodName: m.method.name,
            amount: m.amount,
            at: m.at,
            reference: m.reference,
          ),
    ];
    return list..sort((a, b) => a.at.compareTo(b.at));
  }

  Future<String> _heldLabel(String id) async {
    final h = await heldAccount(id);
    return h == null ? 'Money for later' : '${h.kind.label} for ${h.name}';
  }
}
