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
}
