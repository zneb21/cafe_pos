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
    PaymentPhotos,
    ReceiptNumbers,
    StaffMembers,
    OrderDiscounts,
    DiscountHolders,
    AuditLog,
    CafeTables,
    TableSessions,
    Settings,
    MenuDocuments,
    PaymentQrs,
    Expenses,
    CashMovements,
    Refunds,
    BusinessDays,
    AppState,
  ],
)
class PosDatabase extends _$PosDatabase {
  PosDatabase(super.executor, {this.businessDay = const BusinessDay()});

  final BusinessDay businessDay;

  static const currentSchema = 11;

  @override
  int get schemaVersion => currentSchema;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(paymentPhotos);
      if (from < 3) await m.createTable(receiptNumbers);
      if (from < 4) {
        await m.createTable(staffMembers);
        await m.addColumn(orders, orders.staffId);
      }
      if (from < 5) {
        await m.createTable(orderDiscounts);
        await m.createTable(discountHolders);
      }
      if (from < 6) {
        await m.addColumn(refunds, refunds.staffId);
        await m.createTable(auditLog);
      }
      if (from < 7) {
        await m.addColumn(orders, orders.prepStage);
        await m.addColumn(orders, orders.prepAt);
        // Orders from before the queue existed were made long ago.
        await customStatement("UPDATE orders SET prep_stage = 'done'");
      }
      if (from < 8) await m.addColumn(orders, orders.orderType);
      if (from < 9) {
        await m.addColumn(orders, orders.tableId);
        await m.createTable(cafeTables);
        await m.createTable(tableSessions);
      }
      if (from < 10) {
        await m.addColumn(orders, orders.vatStatus);
        await m.createTable(settings);
        await m.createTable(menuDocuments);
        await m.createTable(paymentQrs);
        await m.createTable(expenses);
      }
      if (from < 11) {
        // Databases older than 5 got the table above, already complete.
        if (from >= 5) {
          await m.addColumn(orderDiscounts, orderDiscounts.ruleVersion);
        }
        await m.createTable(appState);
      }
    },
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

  /// Undoes a closing, for when more sales come in after closing.
  Future<void> reopenDay(DateTime date) =>
      (update(businessDays)..where((d) => d.date.equals(dateKey(date)))).write(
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
                    d.date.isSmallerThanValue(dateKey(date)),
              )
              ..orderBy([(d) => OrderingTerm(expression: d.date)]))
            .get();
    return [for (final r in rows) DateTime.parse(r.date)];
  }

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
    return [
      for (final r in await q.get())
        UncheckedPayment(
          paymentId: r.readTable(payments).id,
          orderNumber: r.readTable(orders).number,
          methodName: r.readTable(payments).methodName,
          amount: Money(r.readTable(payments).amount),
          at: r.readTable(payments).at,
          reference: r.readTable(payments).reference,
        ),
    ];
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
  /// transaction, replacing what was stored before. [finishesDraft] also
  /// forgets the order being built, so a crash right after a sale can
  /// never bring the same order back to be sold twice.
  Future<void> saveOrder(Order order, {bool finishesDraft = false}) =>
      transaction(() async {
        if (finishesDraft) await setState(draftKey, null);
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
            staffId: Value(order.staffId),
            orderType: Value(order.type.name),
            tableId: Value(order.tableId),
            vatStatus: Value(order.vatStatus.name),
          ),
        );

        await (delete(orderLines)
          ..where((l) => l.orderId.equals(order.id))).go();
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

        await (delete(orderDiscounts)
          ..where((d) => d.orderId.equals(order.id))).go();
        await (delete(discountHolders)
          ..where((d) => d.orderId.equals(order.id))).go();
        switch (order.discount) {
          case null:
            break;
          case final StatutoryDiscount d:
            await into(orderDiscounts).insert(
              OrderDiscountsCompanion.insert(
                orderId: order.id,
                kind: 'statutory',
                diners: Value(d.diners),
                lineIndexes: Value(d.lineIndexes?.join(',')),
                ruleVersion: Value(d.ruleVersion),
              ),
            );
            for (final (i, h) in d.holders.indexed) {
              await into(discountHolders).insert(
                DiscountHoldersCompanion.insert(
                  orderId: order.id,
                  position: i,
                  type: h.type.name,
                  idNumber: h.idNumber,
                  name: h.name,
                ),
              );
            }
          case final ManualDiscount d:
            await into(orderDiscounts).insert(
              OrderDiscountsCompanion.insert(
                orderId: order.id,
                kind: 'manual',
                manualKind: Value(d.kind.name),
                reason: Value(d.reason),
                percentBasisPoints: Value(d.percentBasisPoints),
                amount: Value(d.amount?.centavos),
              ),
            );
        }

        // Refunds are never taken back: only the new ones are added.
        final savedRefunds =
            await (selectOnly(refunds)
                  ..addColumns([refunds.id.count()])
                  ..where(refunds.orderId.equals(order.id)))
                .map((r) => r.read(refunds.id.count())!)
                .getSingle();
        for (final r in order.refunds.skip(savedRefunds)) {
          await addRefund(r);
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
  /// Moves an order on the making queue. Kept apart from [saveOrder] so a
  /// payment saved from an older copy of the order never moves it back.
  Future<void> setPrepStage(String orderId, PrepStage stage, DateTime at) =>
      (update(orders)..where((o) => o.id.equals(orderId))).write(
        OrdersCompanion(prepStage: Value(stage.name), prepAt: Value(at)),
      );

  /// The making queue for a business day: orders not done or voided,
  /// oldest first.
  Future<List<Order>> prepQueue(DateTime date) => _load(
    select(orders)
      ..where(
        (o) =>
            o.businessDate.equals(dateKey(date)) &
            o.voidReason.isNull() &
            o.prepStage.equals(PrepStage.done.name).not(),
      )
      ..orderBy([(o) => OrderingTerm(expression: o.createdAt)]),
  );

  Future<void> markPaymentVerified(String paymentId) => (update(payments)
    ..where(
      (p) => p.id.equals(paymentId),
    )).write(const PaymentsCompanion(verified: Value(true)));

  // ----------------------------------------------------------------- staff

  Future<void> addStaff(StaffMember member, PinHash pin, {DateTime? at}) =>
      into(staffMembers).insert(
        StaffMembersCompanion.insert(
          id: member.id,
          name: member.name.trim(),
          role: member.role.name,
          pinSalt: pin.salt,
          pinHash: pin.hash,
          active: Value(member.active),
          createdAt: at ?? DateTime.now(),
        ),
      );

  /// Staff in the order they were added; only those who can sign in
  /// unless [includeInactive].
  Future<List<StaffMember>> staff({bool includeInactive = false}) async {
    final q = select(staffMembers)
      ..orderBy([(s) => OrderingTerm(expression: s.createdAt)]);
    if (!includeInactive) q.where((s) => s.active.equals(true));
    return [
      for (final r in await q.get())
        StaffMember(
          id: r.id,
          name: r.name,
          role: StaffRole.values.byName(r.role),
          active: r.active,
        ),
    ];
  }

  Future<PinHash?> staffPin(String staffId) async {
    final r =
        await (select(staffMembers)
          ..where((s) => s.id.equals(staffId))).getSingleOrNull();
    return r == null ? null : PinHash(salt: r.pinSalt, hash: r.pinHash);
  }

  Future<void> updateStaff(
    String staffId, {
    String? name,
    StaffRole? role,
    bool? active,
    PinHash? pin,
  }) => (update(staffMembers)..where((s) => s.id.equals(staffId))).write(
    StaffMembersCompanion(
      name: name == null ? const Value.absent() : Value(name.trim()),
      role: role == null ? const Value.absent() : Value(role.name),
      active: active == null ? const Value.absent() : Value(active),
      pinSalt: pin == null ? const Value.absent() : Value(pin.salt),
      pinHash: pin == null ? const Value.absent() : Value(pin.hash),
    ),
  );

  // ------------------------------------------------------ receipt numbers

  /// Records (or corrects) the booklet number written for an order.
  Future<void> setReceiptNumber(
    String orderId,
    String number, {
    DateTime? at,
  }) => into(receiptNumbers).insertOnConflictUpdate(
    ReceiptNumbersCompanion.insert(
      orderId: orderId,
      number: number.trim(),
      recordedAt: at ?? DateTime.now(),
    ),
  );

  Future<String?> receiptNumberOf(String orderId) async =>
      (await (select(receiptNumbers)
            ..where((r) => r.orderId.equals(orderId))).getSingleOrNull())
          ?.number;

  /// The booklet number recorded most recently, to suggest the next one.
  Future<String?> lastReceiptNumber() async =>
      (await (select(receiptNumbers)
                ..orderBy([(r) => OrderingTerm.desc(r.recordedAt)])
                ..limit(1))
              .getSingleOrNull())
          ?.number;

  /// Order numbers of other orders that already used [number], for a
  /// duplicate warning.
  Future<List<int>> ordersUsingReceiptNumber(
    String number, {
    String? exceptOrderId,
  }) async {
    final q = select(receiptNumbers).join([
      innerJoin(orders, orders.id.equalsExp(receiptNumbers.orderId)),
    ])..where(receiptNumbers.number.equals(number.trim()));
    if (exceptOrderId != null) {
      q.where(receiptNumbers.orderId.equals(exceptOrderId).not());
    }
    return [for (final r in await q.get()) r.readTable(orders).number];
  }

  // -------------------------------------------------------- payment photos

  /// Attaches a receipt photo, already saved as [fileName] in the photos
  /// folder, to a payment.
  Future<void> addPaymentPhoto(
    String paymentId,
    String fileName, {
    DateTime? at,
  }) => into(paymentPhotos).insert(
    PaymentPhotosCompanion.insert(
      paymentId: paymentId,
      fileName: fileName,
      takenAt: at ?? DateTime.now(),
    ),
  );

  /// Removes a photo's record and returns its file name so the caller can
  /// delete the file, or null if there was no such photo.
  Future<String?> removePaymentPhoto(int id) async {
    final row =
        await (select(paymentPhotos)
          ..where((p) => p.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    await (delete(paymentPhotos)..where((p) => p.id.equals(id))).go();
    return row.fileName;
  }

  /// Receipt photos with their payment and order, newest first. Narrow by
  /// business day, payment method or one order.
  Future<List<PaymentPhotoEntry>> paymentPhotoEntries({
    DateTime? day,
    String? methodId,
    String? orderId,
  }) async {
    final q = select(paymentPhotos).join([
      innerJoin(payments, payments.id.equalsExp(paymentPhotos.paymentId)),
      innerJoin(orders, orders.id.equalsExp(payments.orderId)),
    ]);
    if (day != null) {
      q.where(
        payments.at.isBetweenValues(
          businessDay.startOf(day),
          businessDay.endOf(day),
        ),
      );
    }
    if (methodId != null) q.where(payments.methodId.equals(methodId));
    if (orderId != null) q.where(orders.id.equals(orderId));
    q.orderBy([
      OrderingTerm.desc(payments.at),
      OrderingTerm.desc(paymentPhotos.takenAt),
    ]);
    final rows = await q.get();
    return [
      for (final r in rows)
        PaymentPhotoEntry(
          id: r.readTable(paymentPhotos).id,
          fileName: r.readTable(paymentPhotos).fileName,
          takenAt: r.readTable(paymentPhotos).takenAt,
          paymentId: r.readTable(payments).id,
          methodId: r.readTable(payments).methodId,
          methodName: r.readTable(payments).methodName,
          amount: Money(r.readTable(payments).amount),
          paidAt: r.readTable(payments).at,
          reference: r.readTable(payments).reference,
          verified: r.readTable(payments).verified,
          orderId: r.readTable(orders).id,
          orderNumber: r.readTable(orders).number,
          customerName: r.readTable(orders).customerName,
        ),
    ];
  }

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
      staffId: Value(r.staffId),
    ),
  );

  // ------------------------------------------------------------- app state

  /// Where the order being built is kept.
  static const draftKey = 'device.draft';

  /// Set while restored photos still have to be put in place.
  static const photosPendingKey = 'device.photosPending';

  Future<String?> state(String key) async =>
      (await (select(appState)
            ..where((s) => s.key.equals(key))).getSingleOrNull())
          ?.value;

  /// Saves, or (with null) forgets, a value.
  Future<void> setState(String key, String? value) =>
      value == null
          ? (delete(appState)..where((s) => s.key.equals(key))).go()
          : into(appState).insertOnConflictUpdate(
            AppStateCompanion.insert(key: key, value: value),
          );

  // -------------------------------------------------------------- settings

  Future<CafeSettings> cafeSettings() async => CafeSettings.fromMap({
    for (final r in await select(settings).get()) r.key: r.value,
  });

  Future<void> saveCafeSettings(CafeSettings s) => transaction(() async {
    await delete(settings).go();
    for (final MapEntry(:key, :value) in s.toMap().entries) {
      await into(
        settings,
      ).insert(SettingsCompanion.insert(key: key, value: value));
    }
  });

  /// The saved menu, or null before it is first saved.
  Future<String?> menuJson() async =>
      (await select(menuDocuments).getSingleOrNull())?.json;

  Future<void> saveMenuJson(String json, DateTime at) =>
      into(menuDocuments).insertOnConflictUpdate(
        MenuDocumentsCompanion.insert(
          id: const Value(1),
          json: json,
          updatedAt: at,
        ),
      );

  Future<Map<String, Uint8List>> paymentQrCodes() async => {
    for (final r in await select(paymentQrs).get()) r.methodId: r.image,
  };

  /// Saves, or (with null) removes, a method's QR picture.
  Future<void> setPaymentQr(String methodId, Uint8List? image) =>
      image == null
          ? (delete(paymentQrs)..where((q) => q.methodId.equals(methodId))).go()
          : into(paymentQrs).insertOnConflictUpdate(
            PaymentQrsCompanion.insert(methodId: methodId, image: image),
          );

  // -------------------------------------------------------------- expenses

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
        ),
    ];
  }

  // --------------------------------------------------------------- reports

  /// Sales, mix, discounts and expenses for business days [from] to [to].
  Future<SalesReport> report(DateTime from, DateTime to) async {
    final start = businessDay.startOf(from);
    final end = businessDay.endOf(to);
    final dayKeys = [
      for (
        var d = DateTime(from.year, from.month, from.day);
        !d.isAfter(to);
        d = DateTime(d.year, d.month, d.day + 1)
      )
        dateKey(d),
    ];
    final ordersInRange = await _load(
      select(orders)..where((o) => o.businessDate.isIn(dayKeys)),
    );
    final refundRows =
        await (select(refunds)
          ..where((r) => r.at.isBetweenValues(start, end))).get();
    return SalesReport.compute(
      start: start,
      end: end,
      orders: ordersInRange,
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
      expenses: await expensesBetween(start, end),
      businessDay: businessDay,
    );
  }

  // ---------------------------------------------------------------- backup

  /// How many orders are saved, to describe a backup.
  Future<int> orderCount() async {
    final count = orders.id.count();
    return (await (selectOnly(orders)..addColumns([count])).getSingle()).read(
          count,
        ) ??
        0;
  }

  /// Whether SQLite finds the file sound.
  Future<bool> isSound() async {
    final rows = await customSelect('PRAGMA integrity_check').get();
    return rows.length == 1 && rows.single.data.values.first == 'ok';
  }

  /// Writes a consistent copy of the whole database to [path].
  Future<void> copyTo(String path) => customStatement('VACUUM INTO ?', [path]);

  /// Replaces everything in this database with what is in [source], a
  /// backup opened (and so upgraded) as its own database. What belongs to
  /// this device ("device." state) stays, except the order being built.
  /// [photosPending] notes, in the same step, that the restored photos
  /// still have to be put in place.
  Future<void> replaceWith(
    PosDatabase source, {
    bool photosPending = false,
  }) async {
    final mine =
        await (select(appState)..where((s) => s.key.like('device.%'))).get();
    // Foreign keys can only be switched off outside a transaction.
    await customStatement('PRAGMA foreign_keys = OFF');
    try {
      await transaction(() async {
        for (final table in allTables) {
          final name = table.actualTableName;
          await customStatement('DELETE FROM "$name"');
          final rows = await source.customSelect('SELECT * FROM "$name"').get();
          for (final row in rows) {
            final cols = row.data.keys.toList();
            await customInsert(
              'INSERT INTO "$name" (${cols.map((c) => '"$c"').join(', ')}) '
              'VALUES (${List.filled(cols.length, '?').join(', ')})',
              variables: [for (final c in cols) Variable(row.data[c])],
            );
          }
        }
        await (delete(appState)..where((s) => s.key.like('device.%'))).go();
        for (final s in mine) {
          if (s.key != draftKey) await setState(s.key, s.value);
        }
        if (photosPending) await setState(photosPendingKey, 'true');
      });
    } finally {
      await customStatement('PRAGMA foreign_keys = ON');
    }
  }

  // ---------------------------------------------------------------- tables

  /// Adds a table at the end of its area, or updates one.
  Future<void> saveTable(CafeTable t) => transaction(() async {
    final existing =
        await (select(cafeTables)
          ..where((r) => r.id.equals(t.id))).getSingleOrNull();
    final position =
        existing?.position ??
        (await (selectOnly(cafeTables)..addColumns([
                  cafeTables.position.max(),
                ])).map((r) => r.read(cafeTables.position.max())).getSingle() ??
                -1) +
            1;
    await into(cafeTables).insertOnConflictUpdate(
      CafeTablesCompanion.insert(
        id: t.id,
        name: t.name,
        area: t.area.name,
        seats: t.seats,
        minimumSpend: Value(t.minimumSpend?.centavos),
        position: position,
        active: const Value(true),
      ),
    );
  });

  /// Takes a table off the floor plan. Refused while guests are seated.
  Future<void> removeTable(String id) => transaction(() async {
    if (await openSessionAt(id) != null) {
      throw StateError('Clear the table before removing it');
    }
    await (update(cafeTables)..where(
      (t) => t.id.equals(id),
    )).write(const CafeTablesCompanion(active: Value(false)));
  });

  /// The floor plan, area by area, in the order tables were added.
  Future<List<CafeTable>> cafeTablesList() async {
    final rows =
        await (select(cafeTables)
              ..where((t) => t.active)
              ..orderBy([(t) => OrderingTerm(expression: t.position)]))
            .get();
    final tables = [for (final r in rows) _table(r)];
    tables.sort((a, b) => a.area.index.compareTo(b.area.index));
    return tables;
  }

  CafeTable _table(CafeTableRow r) => CafeTable(
    id: r.id,
    name: r.name,
    area: TableArea.values.byName(r.area),
    seats: r.seats,
    minimumSpend: r.minimumSpend == null ? null : Money(r.minimumSpend!),
  );

  TableSession _session(TableSessionRow r) => TableSession(
    id: r.id,
    tableId: r.tableId,
    startedAt: r.startedAt,
    endedAt: r.endedAt,
  );

  Future<TableSession?> openSessionAt(String tableId) async {
    final row =
        await (select(tableSessions)..where(
          (s) => s.tableId.equals(tableId) & s.endedAt.isNull(),
        )).getSingleOrNull();
    return row == null ? null : _session(row);
  }

  /// Seats guests at a free table.
  Future<TableSession> seat(String sessionId, String tableId, DateTime at) =>
      transaction(() async {
        if (await openSessionAt(tableId) != null) {
          throw StateError('Someone is already seated there');
        }
        await into(tableSessions).insert(
          TableSessionsCompanion.insert(
            id: sessionId,
            tableId: tableId,
            startedAt: at,
          ),
        );
        return TableSession(id: sessionId, tableId: tableId, startedAt: at);
      });

  /// Clears a table: the guests have left.
  Future<void> endSession(String sessionId, DateTime at) =>
      (update(tableSessions)..where(
        (s) => s.id.equals(sessionId),
      )).write(TableSessionsCompanion(endedAt: Value(at)));

  /// Moves seated guests and their orders to a free table.
  Future<void> moveSession(String sessionId, String toTableId) =>
      transaction(() async {
        final s =
            await (select(tableSessions)
              ..where((r) => r.id.equals(sessionId))).getSingle();
        if (await openSessionAt(toTableId) != null) {
          throw StateError('Someone is already seated there');
        }
        await (update(orders)..where(
          (o) =>
              o.tableId.equals(s.tableId) &
              o.createdAt.isBiggerOrEqualValue(s.startedAt),
        )).write(OrdersCompanion(tableId: Value(toTableId)));
        await (update(tableSessions)..where(
          (r) => r.id.equals(sessionId),
        )).write(TableSessionsCompanion(tableId: Value(toTableId)));
      });

  /// Every table with whoever is seated there and what they ordered.
  Future<List<TableStatus>> tableStatuses() async {
    final tables = await cafeTablesList();
    final sessions = {
      for (final r
          in await (select(tableSessions)
            ..where((s) => s.endedAt.isNull())).get())
        r.tableId: _session(r),
    };
    final seatedIds = sessions.keys.toList();
    final seatedOrders =
        seatedIds.isEmpty
            ? const <Order>[]
            : await _load(
              select(orders)..where(
                (o) => o.tableId.isIn(seatedIds) & o.voidReason.isNull(),
              ),
            );
    return [
      for (final t in tables)
        TableStatus(
          table: t,
          session: sessions[t.id],
          orders: [
            if (sessions[t.id] case final s?)
              for (final o in seatedOrders)
                if (o.tableId == t.id && !o.createdAt.isBefore(s.startedAt)) o,
          ]..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
        ),
    ];
  }

  // ------------------------------------------------------------- audit log

  Future<void> addAudit(AuditEntry e) => into(auditLog).insert(
    AuditLogCompanion.insert(
      at: e.at,
      action: e.action.name,
      detail: e.detail,
      staffId: Value(e.staffId),
      orderId: Value(e.orderId),
      amount: Value(e.amount?.centavos),
    ),
  );

  /// The activity log for one business day, newest first.
  Future<List<AuditEntry>> auditLogOn(DateTime date) async {
    final rows =
        await (select(auditLog)
              ..where(
                (a) => a.at.isBetweenValues(
                  businessDay.startOf(date),
                  businessDay.endOf(date),
                ),
              )
              ..orderBy([
                (a) => OrderingTerm(expression: a.at, mode: OrderingMode.desc),
                (a) => OrderingTerm(expression: a.id, mode: OrderingMode.desc),
              ]))
            .get();
    return [
      for (final a in rows)
        AuditEntry(
          at: a.at,
          action: AuditAction.values.byName(a.action),
          detail: a.detail,
          staffId: a.staffId,
          orderId: a.orderId,
          amount: a.amount == null ? null : Money(a.amount!),
        ),
    ];
  }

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
            staffId: r.staffId,
          ),
      ],
      expenses: await expensesBetween(start, end),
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

    final refundRows =
        await (select(refunds)
              ..where((r) => r.orderId.isIn(ids))
              ..orderBy([(r) => OrderingTerm(expression: r.id)]))
            .get();
    final refundsByOrder = <String, List<Refund>>{};
    for (final r in refundRows) {
      refundsByOrder
          .putIfAbsent(r.orderId, () => [])
          .add(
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
          );
    }

    final discountRows =
        await (select(orderDiscounts)..where((d) => d.orderId.isIn(ids))).get();
    final holderRows =
        await (select(discountHolders)
              ..where((h) => h.orderId.isIn(ids))
              ..orderBy([(h) => OrderingTerm(expression: h.position)]))
            .get();
    final discounts = <String, OrderDiscount>{
      for (final d in discountRows)
        d.orderId:
            d.kind == 'statutory'
                ? StatutoryDiscount(
                  holders: [
                    for (final h in holderRows)
                      if (h.orderId == d.orderId)
                        DiscountHolder(
                          type: SpecialDiscountType.values.byName(h.type),
                          idNumber: h.idNumber,
                          name: h.name,
                        ),
                  ],
                  diners: d.diners,
                  lineIndexes:
                      d.lineIndexes?.split(',').map(int.parse).toList(),
                  ruleVersion: d.ruleVersion,
                )
                : ManualDiscount(
                  kind: ManualDiscountKind.values.byName(d.manualKind!),
                  reason: d.reason!,
                  percentBasisPoints: d.percentBasisPoints,
                  amount: d.amount == null ? null : Money(d.amount!),
                ),
    };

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
          refunds: refundsByOrder[r.id] ?? const [],
          voidReason: r.voidReason,
          staffId: r.staffId,
          discount: discounts[r.id],
          prepStage: PrepStage.values.byName(r.prepStage),
          prepAt: r.prepAt,
          type: OrderType.values.byName(r.orderType),
          tableId: r.tableId,
          vatStatus: VatStatus.values.byName(r.vatStatus),
        ),
    ];
  }
}

/// One receipt photo, with what the gallery shows beside it.
final class PaymentPhotoEntry {
  const PaymentPhotoEntry({
    required this.id,
    required this.fileName,
    required this.takenAt,
    required this.paymentId,
    required this.methodId,
    required this.methodName,
    required this.amount,
    required this.paidAt,
    required this.orderId,
    required this.orderNumber,
    this.reference,
    this.verified = false,
    this.customerName,
  });

  final int id;
  final String fileName;
  final DateTime takenAt;
  final String paymentId;
  final String methodId;
  final String methodName;
  final Money amount;
  final DateTime paidAt;
  final String? reference;
  final bool verified;
  final String orderId;
  final int orderNumber;
  final String? customerName;
}

/// An online payment still to be found in the wallet or bank app.
final class UncheckedPayment {
  const UncheckedPayment({
    required this.paymentId,
    required this.orderNumber,
    required this.methodName,
    required this.amount,
    required this.at,
    this.reference,
  });

  final String paymentId;
  final int orderNumber;
  final String methodName;
  final Money amount;
  final DateTime at;
  final String? reference;
}
