import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

const iced16 = Variant(id: 'i16', name: 'Iced 16oz', price: Money.pesos(175));
const latte = MenuItem(
  id: 'nahum-latte',
  name: 'Nahum Latte',
  categoryId: 'house-blends',
  variants: [iced16],
);
const pastaV = Variant(id: 'one', name: 'Regular', price: Money.pesos(220));
const carbonara = MenuItem(
  id: 'italian-carbonara',
  name: 'Italian Carbonara',
  categoryId: 'pasta',
  station: Station.kitchen,
  variants: [pastaV],
);
const oat = Modifier(id: 'oat-milk', name: 'Oat milk', price: Money.pesos(50));

DateTime t(int day, int hour, [int minute = 0]) =>
    DateTime(2026, 12, day, hour, minute);

/// Takes away what schema 14 added.
Future<void> _backTo13(PosDatabase db) async {
  for (final table in [
    'shift_breaks',
    'shifts',
    'book_loans',
    'shelf_items',
    'cakes',
    'held_moves',
    'held_accounts',
    'stamps',
    'customers',
  ]) {
    await db.customStatement('DROP TABLE $table');
  }
  for (final i in [
    'orders_by_customer',
    'payments_by_method',
    'lines_by_item',
  ]) {
    await db.customStatement('DROP INDEX $i');
  }
  await db.customStatement('ALTER TABLE orders DROP COLUMN channel');
}

/// Takes a database made by today's code back to schema 12.
Future<void> _backTo12(PosDatabase db) async {
  await _backTo13(db);
  for (final table in [
    'deliveries',
    'stock_movements',
    'add_on_parts',
    'recipe_lines',
    'ingredients',
    'suppliers',
  ]) {
    await db.customStatement('DROP TABLE $table');
  }
  for (final c in ['used', 'cost']) {
    await db.customStatement('ALTER TABLE order_lines DROP COLUMN $c');
  }
}

/// And back to schema 11.
Future<void> _backTo11(PosDatabase db) async {
  await _backTo12(db);
  final indexes =
      await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' "
            'AND sql IS NOT NULL',
          )
          .get();
  for (final i in indexes) {
    await db.customStatement('DROP INDEX ${i.read<String>('name')}');
  }
  for (final c in ['gross', 'total', 'vat']) {
    await db.customStatement('ALTER TABLE orders DROP COLUMN $c');
  }
  await db.customStatement('ALTER TABLE order_lines DROP COLUMN net');
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late PosDatabase db;

  setUp(() => db = PosDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Order latteOrder(String id, int number, DateTime at) => Order(
    id: id,
    number: number,
    createdAt: at,
    lines: [
      OrderLine(
        item: latte,
        variant: iced16,
        modifiers: const [oat],
        quantity: 2,
        note: 'less ice',
      ),
      OrderLine(item: carbonara, variant: pastaV),
    ],
  );

  test(
    'an order with lines, modifiers and split payments round-trips',
    () async {
      final order = latteOrder('o1', 1, t(11, 10))
          .pay(
            paymentId: 'p1',
            method: PaymentMethod.cash,
            tendered: const Money.pesos(500),
            at: t(11, 10, 1),
          )
          .pay(
            paymentId: 'p2',
            method: PaymentMethod.gcash,
            tendered: const Money.pesos(170),
            at: t(11, 10, 2),
            reference: '1234',
          );
      await db.saveOrder(order);

      final loaded = (await db.order('o1'))!;
      expect(loaded.total, const Money.pesos(670));
      expect(loaded.status, OrderStatus.paid);
      expect(loaded.lines.first.modifiers.single.name, 'Oat milk');
      expect(loaded.lines.first.note, 'less ice');
      expect(loaded.lines.last.item.station, Station.kitchen);
      expect(loaded.payments.map((p) => p.method.name), ['Cash', 'GCash']);
      expect(loaded.payments.first.change, Money.zero);
      expect(loaded.payments.last.reference, '1234');
    },
  );

  test('saving again replaces lines instead of duplicating them', () async {
    final order = latteOrder('o1', 1, t(11, 10));
    await db.saveOrder(order);
    await db.saveOrder(order);
    expect((await db.order('o1'))!.lines, hasLength(2));
  });

  test('old orders keep their prices when the menu changes', () async {
    await db.saveOrder(latteOrder('o1', 1, t(11, 10)));
    // Later the latte goes up to ₱185; the saved order must not change.
    const newPrice = Variant(
      id: 'i16',
      name: 'Iced 16oz',
      price: Money.pesos(185),
    );
    expect(newPrice.price, isNot(iced16.price));
    expect((await db.order('o1'))!.lines.first.variant.price, iced16.price);
  });

  test(
    'order numbers restart each business day, past midnight included',
    () async {
      expect(await db.nextOrderNumber(t(11, 10)), 1);
      await db.saveOrder(latteOrder('o1', 1, t(11, 10)));
      await db.saveOrder(latteOrder('o2', 2, t(12, 1))); // 1 AM, same day
      expect(await db.nextOrderNumber(t(12, 1, 30)), 3);
      expect(await db.nextOrderNumber(t(12, 10)), 1);
      expect((await db.ordersOn(DateTime(2026, 12, 11))).map((o) => o.id), [
        'o1',
        'o2',
      ]);
    },
  );

  test('unpaid orders are listed until fully paid', () async {
    final tab = latteOrder(
      'tab',
      1,
      t(11, 12),
    ).savePayLater(PayLater.tab, customerName: 'Ana');
    await db.saveOrder(tab);
    expect((await db.unpaidOrders()).single.customerName, 'Ana');

    await db.saveOrder(
      tab.pay(
        paymentId: 'p1',
        method: PaymentMethod.maya,
        tendered: tab.total,
        at: t(11, 15),
        reference: '9',
      ),
    );
    expect(await db.unpaidOrders(), isEmpty);
  });

  test('checking a reference is saved', () async {
    await db.saveOrder(
      latteOrder('o1', 1, t(11, 10)).pay(
        paymentId: 'p1',
        method: PaymentMethod.gcash,
        tendered: const Money.pesos(670),
        at: t(11, 10),
        reference: '77',
      ),
    );
    await db.markPaymentVerified('p1');
    expect((await db.order('o1'))!.payments.single.verified, isTrue);
  });

  test('the money summary comes straight from saved records', () async {
    final day = DateTime(2026, 12, 11);
    await db.openDay(day, const Money.pesos(1000), at: t(11, 9));
    await db.openDay(day, const Money.pesos(5), at: t(11, 9, 5)); // ignored

    // Paid in cash: ₱670 for one order (₱30 change).
    await db.saveOrder(
      latteOrder('o1', 1, t(11, 10)).pay(
        paymentId: 'p1',
        method: PaymentMethod.cash,
        tendered: const Money.pesos(700),
        at: t(11, 10),
      ),
    );
    // Yesterday's account order, paid today by GCash.
    final account = latteOrder(
      'old',
      9,
      t(10, 20),
    ).savePayLater(PayLater.account, customerName: 'Ben', customerId: 'c-ben');
    await db.saveOrder(
      account.pay(
        paymentId: 'p2',
        method: PaymentMethod.gcash,
        tendered: account.total,
        at: t(11, 14),
        reference: '55',
      ),
    );
    // Today's tab, still unpaid.
    await db.saveOrder(
      latteOrder(
        'tab',
        2,
        t(11, 16),
      ).savePayLater(PayLater.tab, customerName: 'Ana'),
    );
    await db.addCashMovement(
      CashMovement(
        kind: CashMovementKind.payOut,
        amount: const Money.pesos(80),
        at: t(11, 12),
        reason: 'Ice',
      ),
    );
    await db.addRefund(
      Refund(
        orderId: 'o1',
        method: PaymentMethod.cash,
        amount: const Money.pesos(50),
        at: t(11, 13),
        reason: 'Oat milk out of stock',
      ),
    );

    final s = await db.moneySummary(day);
    expect(s.sales, const Money.pesos(670 * 2));
    expect(s.collected, const Money.pesos(670 * 2));
    expect(s.collectedFromEarlier, const Money.pesos(670));
    expect(s.newUnpaid, const Money.pesos(670));
    expect(s.outstanding, const Money.pesos(670));
    // 1000 float + 670 cash − 80 paid out − 50 refunded
    expect(s.cash.expected, const Money.pesos(1540));
    expect(s.uncheckedReferences, 1);

    await db.closeDay(day, counted: const Money.pesos(1540), at: t(12, 2));
    final closed = (await db.day(day))!;
    expect(closed.countedCash, 154000);
    expect(closed.closedAt, isNotNull);
  });

  group('payment photos', () {
    Future<void> seed() async {
      // Order 1 today by GCash with no reference, order 2 today by Maya,
      // and order 1 of the next business day by GCash.
      await db.saveOrder(
        latteOrder('a', 1, t(11, 10)).pay(
          paymentId: 'pa',
          method: PaymentMethod.gcash,
          tendered: const Money.pesos(670),
          at: t(11, 10, 1),
        ),
      );
      await db.saveOrder(
        latteOrder('b', 2, t(11, 15)).pay(
          paymentId: 'pb',
          method: PaymentMethod.maya,
          tendered: const Money.pesos(670),
          at: t(11, 15, 1),
          reference: '8812',
        ),
      );
      await db.saveOrder(
        latteOrder('c', 1, t(12, 11)).pay(
          paymentId: 'pc',
          method: PaymentMethod.gcash,
          tendered: const Money.pesos(670),
          at: t(12, 11, 1),
        ),
      );
      await db.addPaymentPhoto('pa', 'pa-1.jpg', at: t(11, 10, 2));
      await db.addPaymentPhoto('pb', 'pb-1.jpg', at: t(11, 15, 2));
      await db.addPaymentPhoto('pc', 'pc-1.jpg', at: t(12, 11, 2));
    }

    test('an e-wallet payment needs no reference', () async {
      await seed();
      final order = (await db.order('a'))!;
      expect(order.status, OrderStatus.paid);
      expect(order.payments.single.reference, isNull);
    });

    test('the gallery lists newest first with the order details', () async {
      await seed();
      final all = await db.paymentPhotoEntries();
      expect(all.map((e) => e.fileName), ['pc-1.jpg', 'pb-1.jpg', 'pa-1.jpg']);
      final b = all[1];
      expect(b.orderNumber, 2);
      expect(b.methodName, 'Maya');
      expect(b.amount, const Money.pesos(670));
      expect(b.reference, '8812');
    });

    test('the gallery filters by business day, method and order', () async {
      await seed();
      final today = await db.paymentPhotoEntries(day: DateTime(2026, 12, 11));
      expect(today.map((e) => e.paymentId), ['pb', 'pa']);
      final gcash = await db.paymentPhotoEntries(methodId: 'gcash');
      expect(gcash.map((e) => e.paymentId), ['pc', 'pa']);
      final orderB = await db.paymentPhotoEntries(orderId: 'b');
      expect(orderB.single.fileName, 'pb-1.jpg');
    });

    test('a photo survives saving its order again', () async {
      await seed();
      await db.saveOrder((await db.order('a'))!);
      expect(await db.paymentPhotoEntries(orderId: 'a'), hasLength(1));
    });

    test('removing a photo returns its file name', () async {
      await seed();
      final id = (await db.paymentPhotoEntries(orderId: 'a')).single.id;
      expect(await db.removePaymentPhoto(id), 'pa-1.jpg');
      expect(await db.removePaymentPhoto(id), isNull);
      expect(await db.paymentPhotoEntries(orderId: 'a'), isEmpty);
    });

    test('a photo must belong to a saved payment', () async {
      expect(db.addPaymentPhoto('nope', 'x.jpg'), throwsA(anything));
    });
  });

  test(
    'a closed day can be reopened, and the last float is remembered',
    () async {
      expect(await db.lastFloat(), isNull);
      await db.openDay(DateTime(2026, 12, 10), const Money.pesos(800));
      await db.openDay(DateTime(2026, 12, 11), const Money.pesos(1000));
      expect(await db.lastFloat(), const Money.pesos(1000));

      await db.closeDay(
        DateTime(2026, 12, 11),
        counted: const Money.pesos(1500),
      );
      expect((await db.day(DateTime(2026, 12, 11)))!.closedAt, isNotNull);
      await db.reopenDay(DateTime(2026, 12, 11));
      final day = (await db.day(DateTime(2026, 12, 11)))!;
      expect(day.closedAt, isNull);
      expect(day.countedCash, isNull);
      expect(day.float, 100000);
    },
  );

  test('unchecked payments lists only online ones of that day', () async {
    await db.saveOrder(
      latteOrder('a', 1, t(11, 10))
          .pay(
            paymentId: 'cash',
            method: PaymentMethod.cash,
            tendered: const Money.pesos(100),
            at: t(11, 10),
          )
          .pay(
            paymentId: 'gcash',
            method: PaymentMethod.gcash,
            tendered: const Money.pesos(570),
            at: t(11, 11),
            reference: '77',
          ),
    );
    await db.saveOrder(
      latteOrder('b', 2, t(11, 12)).pay(
        paymentId: 'maya',
        method: PaymentMethod.maya,
        tendered: const Money.pesos(670),
        at: t(11, 12),
      ),
    );
    await db.saveOrder(
      latteOrder('c', 1, t(12, 12)).pay(
        paymentId: 'next-day',
        method: PaymentMethod.gcash,
        tendered: const Money.pesos(670),
        at: t(12, 12),
      ),
    );
    await db.markPaymentVerified('maya');

    final list = await db.uncheckedPayments(DateTime(2026, 12, 11));
    expect(list.single.paymentId, 'gcash');
    expect(list.single.what, 'Order #1');
    expect(list.single.reference, '77');
    expect(list.single.amount, const Money.pesos(570));
  });

  test('booklet receipt numbers are recorded, corrected and checked', () async {
    await db.saveOrder(latteOrder('a', 1, t(11, 10)));
    await db.saveOrder(latteOrder('b', 2, t(11, 11)));
    expect(await db.lastReceiptNumber(), isNull);

    await db.setReceiptNumber('a', ' 0123 ', at: t(11, 10, 5));
    await db.setReceiptNumber('b', '0124', at: t(11, 11, 5));
    expect(await db.receiptNumberOf('a'), '0123');
    expect(await db.lastReceiptNumber(), '0124');

    expect(await db.ordersUsingReceiptNumber('0123', exceptOrderId: 'b'), [1]);
    expect(
      await db.ordersUsingReceiptNumber('0123', exceptOrderId: 'a'),
      isEmpty,
    );

    await db.setReceiptNumber('a', '0125', at: t(11, 12));
    expect(await db.receiptNumberOf('a'), '0125');
    expect(await db.lastReceiptNumber(), '0125');
  });

  test('staff are kept with hashed PINs and can be turned off', () async {
    await db.addStaff(
      const StaffMember(id: 's1', name: ' Mara ', role: StaffRole.owner),
      PinHash.create('2580'),
      at: t(11, 9),
    );
    await db.addStaff(
      const StaffMember(id: 's2', name: 'Jo', role: StaffRole.cashier),
      PinHash.create('1111'),
      at: t(11, 10),
    );
    expect((await db.staff()).map((m) => m.name), ['Mara', 'Jo']);
    expect((await db.staffPin('s1'))!.matches('2580'), isTrue);

    await db.updateStaff('s2', active: false);
    expect((await db.staff()).single.id, 's1');
    expect(await db.staff(includeInactive: true), hasLength(2));

    await db.updateStaff(
      's1',
      pin: PinHash.create('9999'),
      role: StaffRole.manager,
    );
    expect((await db.staffPin('s1'))!.matches('2580'), isFalse);
    expect((await db.staffPin('s1'))!.matches('9999'), isTrue);
    expect((await db.staff()).single.role, StaffRole.manager);
  });

  test('an order remembers who took it', () async {
    final order = Order(
      id: 'o',
      number: 1,
      createdAt: t(11, 10),
      lines: [OrderLine(item: carbonara, variant: pastaV)],
      staffId: 's1',
    );
    await db.saveOrder(
      order.pay(
        paymentId: 'p',
        method: PaymentMethod.cash,
        tendered: const Money.pesos(220),
        at: t(11, 10),
        staffId: 's1',
      ),
    );
    final loaded = (await db.order('o'))!;
    expect(loaded.staffId, 's1');
    expect(loaded.payments.single.staffId, 's1');
  });

  test('a senior discount with IDs round-trips and sets the total', () async {
    final order = latteOrder('s', 1, t(11, 10)).withDiscount(
      StatutoryDiscount(
        holders: [
          DiscountHolder(
            type: SpecialDiscountType.seniorCitizen,
            idNumber: 'SC-123',
            name: 'Lola Remedios',
          ),
          DiscountHolder(
            type: SpecialDiscountType.pwd,
            idNumber: 'PWD-9',
            name: 'Ben',
          ),
        ],
        diners: 4,
      ),
    );
    await db.saveOrder(order);
    final loaded = (await db.order('s'))!;
    final d = loaded.discount! as StatutoryDiscount;
    expect(d.diners, 4);
    expect(d.holders.map((h) => h.idNumber), ['SC-123', 'PWD-9']);
    expect(d.holders.last.type, SpecialDiscountType.pwd);
    expect(loaded.total, order.total);
    expect(loaded.total < loaded.subtotal, isTrue);

    // Changing to item-based, then to a promo, replaces the old rows.
    await db.saveOrder(
      order.withDiscount(
        StatutoryDiscount(holders: [d.holders.first], lineIndexes: [1]),
      ),
    );
    expect(
      ((await db.order('s'))!.discount! as StatutoryDiscount).lineIndexes,
      [1],
    );
    await db.saveOrder(
      order.withDiscount(
        ManualDiscount(
          kind: ManualDiscountKind.promo,
          reason: 'Opening week',
          percentBasisPoints: 1000,
        ),
      ),
    );
    final promo = (await db.order('s'))!.discount! as ManualDiscount;
    expect(promo.reason, 'Opening week');
    expect(promo.percentBasisPoints, 1000);
    await db.saveOrder(order.withDiscount(null));
    expect((await db.order('s'))!.discount, isNull);
  });

  test('sales in the money summary are after discounts', () async {
    final order = latteOrder('s', 1, t(11, 10)).withDiscount(
      ManualDiscount(
        kind: ManualDiscountKind.employeeMeal,
        reason: 'Staff lunch',
        amount: const Money.pesos(100),
      ),
    );
    await db.saveOrder(
      order.pay(
        paymentId: 'p',
        method: PaymentMethod.cash,
        tendered: const Money.pesos(570),
        at: t(11, 10),
      ),
    );
    final summary = await db.moneySummary(DateTime(2026, 12, 11));
    expect(summary.sales, const Money.pesos(570));
    expect(summary.collected, const Money.pesos(570));
    expect(summary.newUnpaid, Money.zero);
  });

  test(
    'a voided paid order keeps its refunds and nets out the money',
    () async {
      final paid = latteOrder('v', 1, t(11, 10)).pay(
        paymentId: 'pv',
        method: PaymentMethod.cash,
        tendered: const Money.pesos(1000),
        at: t(11, 10),
      );
      await db.saveOrder(paid);
      final part = paid.refund(
        method: PaymentMethod.cash,
        amount: const Money.pesos(50),
        at: t(11, 11),
        reason: 'Wrong size',
        staffId: 'cashier',
      );
      await db.saveOrder(part);
      // Saving again adds nothing new.
      await db.saveOrder(part);
      var loaded = (await db.order('v'))!;
      expect(loaded.refunds, hasLength(1));
      expect(loaded.netPaid, const Money.pesos(620));

      await db.saveOrder(
        loaded.voidWithRefunds('Made by mistake', at: t(11, 12)),
      );
      loaded = (await db.order('v'))!;
      expect(loaded.isVoided, isTrue);
      expect(loaded.refunds.map((r) => r.amount), [
        const Money.pesos(50),
        const Money.pesos(620),
      ]);
      final s = await db.moneySummary(DateTime(2026, 12, 11));
      expect(s.sales, Money.zero);
      expect(s.cash.expected, s.cash.float);
    },
  );

  test('the activity log keeps the day, newest first', () async {
    await db.addAudit(
      AuditEntry(
        at: t(11, 9),
        action: AuditAction.discountGiven,
        detail: 'Order #1: SC',
        staffId: 'cashier',
      ),
    );
    await db.addAudit(
      AuditEntry(
        at: t(11, 15),
        action: AuditAction.orderVoided,
        detail: 'Order #2: made by mistake',
        staffId: 'cashier',
        orderId: 'o2',
        amount: const Money.pesos(175),
      ),
    );
    await db.addAudit(
      AuditEntry(at: t(12, 9), action: AuditAction.wrongPin, detail: 'Joy'),
    );
    final log = await db.auditLogOn(DateTime(2026, 12, 11));
    expect(log.map((e) => e.action), [
      AuditAction.orderVoided,
      AuditAction.discountGiven,
    ]);
    expect(log.first.amount, const Money.pesos(175));
  });

  test(
    'the making queue moves orders along and drops done and voided',
    () async {
      await db.saveOrder(latteOrder('a', 1, t(11, 10)));
      await db.saveOrder(latteOrder('b', 2, t(11, 9)));
      await db.saveOrder(latteOrder('c', 3, t(11, 11)).voided('Mistake'));
      await db.saveOrder(latteOrder('y', 9, t(10, 15)));
      final day = DateTime(2026, 12, 11);
      expect((await db.prepQueue(day)).map((o) => o.id), ['b', 'a']);

      await db.setPrepStage('b', PrepStage.ready, t(11, 12));
      await db.setPrepStage('a', PrepStage.done, t(11, 12));
      final queue = await db.prepQueue(day);
      expect(queue.single.prepStage, PrepStage.ready);
      expect(queue.single.prepAt, t(11, 12));

      // Paying from an older copy of the order does not move it back.
      final old = latteOrder('b', 2, t(11, 9));
      await db.saveOrder(
        old.pay(
          paymentId: 'pb',
          method: PaymentMethod.cash,
          tendered: const Money.pesos(670),
          at: t(11, 13),
        ),
      );
      expect((await db.order('b'))!.prepStage, PrepStage.ready);
    },
  );

  test('tables: seat, order, move, clear and remove', () async {
    final t1 = CafeTable(id: 't1', name: 'Table 1', area: TableArea.indoor);
    final s1 = CafeTable(
      id: 's1',
      name: 'Study 1',
      area: TableArea.studyCorner,
      seats: 4,
      minimumSpend: const Money.pesos(300),
    );
    await db.saveTable(s1);
    await db.saveTable(t1);
    expect((await db.cafeTablesList()).map((t) => t.id), ['t1', 's1']);

    await db.seat('sess', 't1', t(11, 10));
    await expectLater(db.seat('again', 't1', t(11, 10)), throwsStateError);
    await db.saveOrder(
      Order(
        id: 'o',
        number: 1,
        createdAt: t(11, 11),
        lines: latteOrder('x', 1, t(11, 11)).lines,
        tableId: 't1',
        type: OrderType.dineIn,
      ),
    );
    var status = (await db.tableStatuses()).firstWhere(
      (s) => s.table.id == 't1',
    );
    expect(status.isFree, isFalse);
    expect(status.orders.single.id, 'o');
    expect((await db.order('o'))!.type, OrderType.dineIn);

    await db.moveSession('sess', 's1');
    final statuses = await db.tableStatuses();
    expect(statuses.firstWhere((s) => s.table.id == 't1').isFree, isTrue);
    status = statuses.firstWhere((s) => s.table.id == 's1');
    expect(status.orders.single.tableId, 's1');
    expect(status.table.minimumSpend, const Money.pesos(300));

    await expectLater(db.removeTable('s1'), throwsStateError);
    await db.endSession('sess', t(11, 12));
    await db.removeTable('s1');
    expect((await db.cafeTablesList()).map((t) => t.id), ['t1']);
  });

  test('closing a day that was never opened is refused', () async {
    expect(
      () => db.closeDay(DateTime(2026, 1, 1), counted: Money.zero),
      throwsStateError,
    );
  });

  test('sales survive closing and reopening the app', () async {
    final dir = await Directory.systemTemp.createTemp('nahum_db_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/pos.sqlite');

    final first = PosDatabase(NativeDatabase(file));
    for (var i = 1; i <= 100; i++) {
      await first.saveOrder(
        latteOrder('o$i', i, t(11, 10, i % 60)).pay(
          paymentId: 'p$i',
          method: PaymentMethod.cash,
          tendered: const Money.pesos(670),
          at: t(11, 11),
        ),
      );
    }
    await first.close();

    final second = PosDatabase(NativeDatabase(file));
    addTearDown(second.close);
    final orders = await second.ordersOn(DateTime(2026, 12, 11));
    expect(orders, hasLength(100));
    expect(orders.every((o) => o.status == OrderStatus.paid), isTrue);
    final summary = await second.moneySummary(DateTime(2026, 12, 11));
    expect(summary.collected, const Money.pesos(670 * 100));
  });

  test('a version 1 database gains the newer tables on upgrade', () async {
    final dir = await Directory.systemTemp.createTemp('nahum_db_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/pos.sqlite');

    // Make a database as version 1 left it: no photos table.
    final old = PosDatabase(NativeDatabase(file));
    await old.saveOrder(
      latteOrder('o1', 1, t(11, 10)).pay(
        paymentId: 'p1',
        method: PaymentMethod.gcash,
        tendered: const Money.pesos(670),
        at: t(11, 11),
      ),
    );
    await _backTo11(old);
    await old.customStatement('DROP TABLE app_state');
    await old.customStatement('DROP TABLE expenses');
    await old.customStatement('DROP TABLE payment_qrs');
    await old.customStatement('DROP TABLE menu_documents');
    await old.customStatement('DROP TABLE settings');
    await old.customStatement('ALTER TABLE orders DROP COLUMN vat_status');
    await old.customStatement('DROP TABLE table_sessions');
    await old.customStatement('DROP TABLE cafe_tables');
    await old.customStatement('ALTER TABLE orders DROP COLUMN table_id');
    await old.customStatement('ALTER TABLE orders DROP COLUMN order_type');
    await old.customStatement('ALTER TABLE orders DROP COLUMN prep_stage');
    await old.customStatement('ALTER TABLE orders DROP COLUMN prep_at');
    await old.customStatement('DROP TABLE audit_log');
    await old.customStatement('ALTER TABLE refunds DROP COLUMN staff_id');
    await old.customStatement('DROP TABLE discount_holders');
    await old.customStatement('DROP TABLE order_discounts');
    await old.customStatement('DROP TABLE staff_members');
    await old.customStatement('ALTER TABLE orders DROP COLUMN staff_id');
    await old.customStatement('DROP TABLE receipt_numbers');
    await old.customStatement('DROP TABLE payment_photos');
    await old.customStatement('PRAGMA user_version = 1');
    await old.close();

    final upgraded = PosDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    expect((await upgraded.order('o1'))!.status, OrderStatus.paid);
    await upgraded.addPaymentPhoto('p1', 'p1-1.jpg');
    expect(await upgraded.paymentPhotoEntries(), hasLength(1));
    await upgraded.setReceiptNumber('o1', '0001');
    expect(await upgraded.receiptNumberOf('o1'), '0001');
    expect((await upgraded.order('o1'))!.staffId, isNull);
    expect(await upgraded.staff(), isEmpty);
    expect((await upgraded.order('o1'))!.prepStage, PrepStage.done);
  });

  test(
    'a schema 12 database gains stock, and old sales stay as sold',
    () async {
      final dir = await Directory.systemTemp.createTemp('nahum_db_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/pos.sqlite');
      final old = PosDatabase(NativeDatabase(file));
      await old.saveOrder(
        latteOrder(
          'o1',
          1,
          t(11, 10),
        ).savePayLater(PayLater.tab, customerName: 'Ana'),
      );
      await _backTo12(old);
      await old.customStatement('PRAGMA user_version = 12');
      await old.close();

      final db = PosDatabase(NativeDatabase(file));
      addTearDown(db.close);
      const beans = Ingredient(
        id: 'beans',
        name: 'Beans',
        unit: StockUnit.gram,
        onHand: 1000000,
        cost: Money.pesos(800),
      );
      await db.saveIngredient(beans, at: t(11, 11));
      await db.saveRecipe('nahum-latte', 'i16', const [
        RecipePart('beans', 18000),
      ]);
      // Paying an order made before stock existed uses nothing now.
      final o = (await db.order('o1'))!;
      await db.saveOrder(
        o.pay(
          paymentId: 'p1',
          method: PaymentMethod.cash,
          tendered: o.total,
          at: t(11, 12),
        ),
      );
      expect((await db.recipeBook()).ingredients['beans']!.onHand, 1000000);
      final day = await db.report(
        DateTime(2026, 12, 11),
        DateTime(2026, 12, 11),
      );
      expect(day.hasCosts, isFalse);
      expect(day.salesWithoutCost, day.sales);
    },
  );

  test('schema 10 discounts keep the rule they were charged with', () async {
    final dir = await Directory.systemTemp.createTemp('nahum_db_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/pos.sqlite');
    Order athlete(String id) => Order(
      id: id,
      number: 1,
      createdAt: DateTime(2026, 12, 11, 10),
      lines: [
        OrderLine(
          item: const MenuItem(
            id: 'x',
            name: 'Party tray',
            categoryId: 'c',
            variants: [Variant(id: 'v', name: 'One', price: Money.pesos(1120))],
          ),
          variant: const Variant(
            id: 'v',
            name: 'One',
            price: Money.pesos(1120),
          ),
        ),
      ],
      discount: StatutoryDiscount(
        holders: [
          DiscountHolder(
            type: SpecialDiscountType.naac,
            idNumber: 'N-1',
            name: 'Hidilyn',
          ),
        ],
      ),
    );

    final old = PosDatabase(NativeDatabase(file));
    await old.saveOrder(athlete('before'));
    await _backTo11(old);
    await old.customStatement('DROP TABLE app_state');
    await old.customStatement(
      'ALTER TABLE order_discounts DROP COLUMN rule_version',
    );
    await old.customStatement('PRAGMA user_version = 10');
    await old.close();

    final db = PosDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.order('before'))!.total, const Money.pesos(800));
    // The amounts charged were worked out for the older orders too.
    final day = DateTime(2026, 12, 11);
    expect((await db.report(day, day)).sales, const Money.pesos(800));
    await db.saveOrder(athlete('after'));
    expect((await db.order('after'))!.total, const Money.pesos(896));
  });

  test(
    'unclosed earlier days and the last time the register was used',
    () async {
      final db = PosDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      expect(await db.lastActivity(), isNull);
      for (final d in [8, 9, 10, 11]) {
        await db.openDay(
          DateTime(2026, 12, d),
          const Money.pesos(500),
          at: DateTime(2026, 12, d, 9),
        );
      }
      await db.closeDay(DateTime(2026, 12, 9), counted: Money.zero);
      expect(await db.unclosedDaysBefore(DateTime(2026, 12, 11)), [
        DateTime(2026, 12, 8),
        DateTime(2026, 12, 10),
      ]);
      expect(await db.lastActivity(), DateTime(2026, 12, 11, 9));
    },
  );

  test('restoring keeps this device\'s own state but not its draft', () async {
    final here = PosDatabase(NativeDatabase.memory());
    final backup = PosDatabase(NativeDatabase.memory());
    addTearDown(here.close);
    addTearDown(backup.close);
    await here.setState('device.backupCopiedAt', 'mine');
    await here.setState(PosDatabase.draftKey, 'half an order');
    await backup.setState('device.backupCopiedAt', 'theirs');
    await backup.setState('shared', 'theirs');
    await here.replaceWith(backup, photosPending: true);
    expect(await here.state('device.backupCopiedAt'), 'mine');
    expect(await here.state('shared'), 'theirs');
    expect(await here.state(PosDatabase.draftKey), isNull);
    expect(await here.state(PosDatabase.photosPendingKey), 'true');
    expect(await here.isSound(), isTrue);
  });
}
