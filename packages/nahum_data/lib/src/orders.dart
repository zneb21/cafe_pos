part of 'database.dart';

/// Orders with their lines, payments and discounts.
extension OrderRecords on PosDatabase {
  /// The next order number for the business day of [at], starting at 1.
  Future<int> nextOrderNumber(DateTime at) async {
    final key = PosDatabase.dateKey(businessDay.dateOf(at));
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
  ///
  /// Stock moves in the same step. When this voids the order, [wasMade]
  /// says its ingredients are gone, and [at] when that was.
  Future<void> saveOrder(
    Order order, {
    bool finishesDraft = false,
    bool wasMade = false,
    DateTime? at,
  }) => transaction(() async {
    final bill = order.bill;
    final stock = await _stockFor(order, wasMade: wasMade, at: at);
    if (finishesDraft) await setState(PosDatabase.draftKey, null);
    await into(orders).insertOnConflictUpdate(
      OrdersCompanion.insert(
        id: order.id,
        number: order.number,
        businessDate: PosDatabase.dateKey(businessDay.dateOf(order.createdAt)),
        createdAt: order.createdAt,
        customerName: Value(order.customerName),
        customerId: Value(order.customerId),
        payLater: Value(order.payLater?.name),
        voidReason: Value(order.voidReason),
        staffId: Value(order.staffId),
        orderType: Value(order.type.name),
        channel: Value(order.channel),
        tableId: Value(order.tableId),
        vatStatus: Value(order.vatStatus.name),
        gross: Value(order.subtotal.centavos),
        total: Value(bill.amountDue.centavos),
        vat: Value(bill.vatAmount.centavos),
      ),
    );

    if (!order.needsMaking) {
      await (update(orders)..where(
        (o) => o.id.equals(order.id),
      )).write(OrdersCompanion(prepStage: Value(PrepStage.done.name)));
    }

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
          net: Value(order.netOf(line).centavos),
          used: Value(stock[i].used),
          cost: Value(stock[i].cost),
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
    await _checkHeld({
      for (final p in order.payments)
        if (p.method.id.startsWith('held:')) p.method.id.substring(5),
    });
    await _stampsFor(order);
  });

  /// Saves several orders together, or none of them: one payment that
  /// clears a customer's balance.
  Future<void> saveOrders(Iterable<Order> list) => transaction(() async {
    for (final o in list) {
      await saveOrder(o);
    }
  });

  /// Moves an order on the making queue. Kept apart from [saveOrder] so a
  /// payment saved from an older copy of the order never moves it back.
  Future<void> setPrepStage(String orderId, PrepStage stage, DateTime at) =>
      (update(orders)..where((o) => o.id.equals(orderId))).write(
        OrdersCompanion(prepStage: Value(stage.name), prepAt: Value(at)),
      );

  /// The making queue for a business day: orders not done or voided,
  /// oldest first.
  Future<List<Order>> prepQueue(DateTime date) => _load(
    (o) =>
        o.businessDate.equals(PosDatabase.dateKey(date)) &
        o.voidReason.isNull() &
        o.prepStage.equals(PrepStage.done.name).not(),
    orderBy: (o) => OrderingTerm(expression: o.createdAt),
  );

  /// Ticks a payment's reference as checked in the wallet or bank app.
  Future<void> markPaymentVerified(String paymentId) async {
    final found = await (update(payments)..where(
      (p) => p.id.equals(paymentId),
    )).write(const PaymentsCompanion(verified: Value(true)));
    if (found > 0) return;
    await (update(heldMoves)..where(
      (m) => m.id.equals(paymentId),
    )).write(const HeldMovesCompanion(verified: Value(true)));
  }

  /// What sold most since [since] within two hours of [at]'s time of day,
  /// best first, so the register can offer what people order at this hour.
  /// Empty until there is enough history to mean anything.
  Future<List<String>> popularAround(
    DateTime at, {
    required DateTime since,
    int limit = 6,
    int leastOrders = 20,
  }) async {
    final hours = [
      for (var h = -2; h <= 2; h++)
        "'${((at.hour + h) % 24).toString().padLeft(2, '0')}'",
    ].join(',');
    final from =
        'orders.void_reason IS NULL AND JULIANDAY(orders.created_at) >= '
        'JULIANDAY(?1) AND SUBSTR(orders.created_at, 12, 2) IN ($hours)';
    final start = Variable(since.toUtc().toIso8601String());
    final n =
        await customSelect(
          'SELECT COUNT(*) AS n FROM orders WHERE $from',
          variables: [start],
        ).getSingle();
    if (n.read<int>('n') < leastOrders) return const [];
    final rows =
        await customSelect(
          'SELECT l.item_id AS id, SUM(l.quantity) AS sold FROM order_lines l '
          'JOIN orders ON orders.id = l.order_id WHERE $from '
          'GROUP BY l.item_id ORDER BY sold DESC, l.item_id LIMIT $limit',
          variables: [start],
        ).get();
    return [for (final r in rows) r.read<String>('id')];
  }

  /// The order made most recently, for "same again".
  Future<Order?> lastOrder() async {
    final id =
        await (selectOnly(orders)
              ..addColumns([orders.id])
              ..where(orders.voidReason.isNull())
              ..orderBy([
                OrderingTerm.desc(orders.businessDate),
                OrderingTerm.desc(orders.number),
              ])
              ..limit(1))
            .map((r) => r.read(orders.id)!)
            .getSingleOrNull();
    return id == null ? null : order(id);
  }

  Future<Order?> order(String id) async {
    final list = await _load((o) => o.id.equals(id));
    return list.isEmpty ? null : list.single;
  }

  /// Orders of one business day, in order of number.
  Future<List<Order>> ordersOn(DateTime date) => _load(
    (o) => o.businessDate.equals(PosDatabase.dateKey(date)),
    orderBy: (o) => OrderingTerm(expression: o.number),
  );

  /// Orders of business days [from] to [to], voided ones included, oldest
  /// first.
  Future<List<Order>> ordersBetween(DateTime from, DateTime to) => _load(
    (o) => o.businessDate.isBetweenValues(
      PosDatabase.dateKey(from),
      PosDatabase.dateKey(to),
    ),
    orderBy: (o) => OrderingTerm(expression: o.createdAt),
  );

  /// Every pay-later order that still has a balance, oldest first.
  Future<List<Order>> unpaidOrders() async {
    final saved = await _load(
      (o) => _owed(o),
      orderBy: (o) => OrderingTerm(expression: o.createdAt),
    );
    return [
      for (final o in saved)
        if (o.balance > Money.zero) o,
    ];
  }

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

  /// Order id → booklet number, for orders made on these business days.
  Future<Map<String, String>> receiptNumbersBetween(
    DateTime from,
    DateTime to,
  ) async {
    final q = select(receiptNumbers).join([
      innerJoin(orders, orders.id.equalsExp(receiptNumbers.orderId)),
    ])..where(
      orders.businessDate.isBetweenValues(
        PosDatabase.dateKey(from),
        PosDatabase.dateKey(to),
      ),
    );
    return {
      for (final r in await q.get())
        r.readTable(receiptNumbers).orderId: r.readTable(receiptNumbers).number,
    };
  }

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

  /// Pay-later orders with a balance, at [until] if given.
  Expression<bool> _owed($OrdersTable o, {DateTime? until}) {
    final before =
        until == null
            ? ''
            : ' AND JULIANDAY(p.at) < '
                "JULIANDAY('${until.toUtc().toIso8601String()}')";
    return o.payLater.isNotNull() &
        o.voidReason.isNull() &
        CustomExpression<bool>(
          '(SELECT COALESCE(SUM(p.amount), 0) FROM payments p '
          'WHERE p.order_id = orders.id$before) < orders.total',
        );
  }

  /// Works out the stored totals of orders saved before schema 12.
  Future<void> fillTotals() async {
    final dates =
        await (selectOnly(orders, distinct: true)..addColumns([
          orders.businessDate,
        ])).map((r) => r.read(orders.businessDate)!).get();
    for (final date in dates) {
      final saved = await _load((o) => o.businessDate.equals(date));
      await batch((b) {
        for (final o in saved) {
          final bill = o.bill;
          b.update(
            orders,
            OrdersCompanion(
              gross: Value(o.subtotal.centavos),
              total: Value(bill.amountDue.centavos),
              vat: Value(bill.vatAmount.centavos),
            ),
            where: (r) => r.id.equals(o.id),
          );
          for (final (i, line) in o.lines.indexed) {
            b.update(
              orderLines,
              OrderLinesCompanion(net: Value(o.netOf(line).centavos)),
              where: (r) => r.orderId.equals(o.id) & r.position.equals(i),
            );
          }
        }
      });
    }
  }

  /// The orders matching [where] with everything that belongs to them.
  /// For many orders the rest is found with the same condition instead of
  /// a list of ids, which SQLite would refuse; for few, the list is faster.
  Future<List<Order>> _load(
    Expression<bool> Function($OrdersTable o) where, {
    OrderingTerm Function($OrdersTable o)? orderBy,
  }) async {
    final q = select(orders)..where(where);
    if (orderBy != null) q.orderBy([orderBy]);
    final rows = await q.get();
    if (rows.isEmpty) return const [];
    final few = rows.length <= 500 ? [for (final r in rows) r.id] : null;
    Expression<bool> mine(GeneratedColumn<String> orderId) =>
        few != null
            ? orderId.isIn(few)
            : orderId.isInQuery(
              selectOnly(orders)
                ..addColumns([orders.id])
                ..where(where(orders)),
            );

    final lineRows =
        await (select(orderLines)
              ..where((l) => mine(l.orderId))
              ..orderBy([(l) => OrderingTerm(expression: l.position)]))
            .get();
    final modRows =
        await (select(lineModifiers)
              ..where(
                (m) => m.lineId.isInQuery(
                  selectOnly(orderLines)
                    ..addColumns([orderLines.id])
                    ..where(mine(orderLines.orderId)),
                ),
              )
              ..orderBy([(m) => OrderingTerm(expression: m.position)]))
            .get();
    final payRows =
        await (select(payments)
              ..where((p) => mine(p.orderId))
              ..orderBy([(p) => OrderingTerm(expression: p.at)]))
            .get();

    final refundRows =
        await (select(refunds)
              ..where((r) => mine(r.orderId))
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
        await (select(orderDiscounts)..where((d) => mine(d.orderId))).get();
    final holderRows =
        await (select(discountHolders)
              ..where((h) => mine(h.orderId))
              ..orderBy([(h) => OrderingTerm(expression: h.position)]))
            .get();
    final holdersByOrder = <String, List<DiscountHolder>>{};
    for (final h in holderRows) {
      holdersByOrder
          .putIfAbsent(h.orderId, () => [])
          .add(
            DiscountHolder(
              type: SpecialDiscountType.values.byName(h.type),
              idNumber: h.idNumber,
              name: h.name,
            ),
          );
    }
    final discounts = <String, OrderDiscount>{
      for (final d in discountRows)
        d.orderId:
            d.kind == 'statutory'
                ? StatutoryDiscount(
                  holders: holdersByOrder[d.orderId] ?? const [],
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
              cost: l.cost == null ? null : Money(l.cost!),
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
          channel: r.channel,
          tableId: r.tableId,
          vatStatus: VatStatus.values.byName(r.vatStatus),
        ),
    ];
  }
}
