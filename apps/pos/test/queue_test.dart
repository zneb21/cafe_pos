import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import 'support.dart';

const icedV = Variant(id: 'i16', name: 'Iced 16oz', price: Money.pesos(175));
const latte = MenuItem(
  id: 'latte',
  name: 'Spanish Latte',
  categoryId: 'coffee',
  variants: [icedV],
);
const pastaV = Variant(id: 'one', name: 'Regular', price: Money.pesos(220));
const pasta = MenuItem(
  id: 'pasta',
  name: 'Carbonara',
  categoryId: 'pasta',
  station: Station.kitchen,
  variants: [pastaV],
);
const oat = Modifier(id: 'oat', name: 'Oat milk', price: Money.pesos(50));

Order seeded(
  String id,
  int number,
  DateTime at,
  List<OrderLine> lines, {
  String? name,
}) => Order(
  id: id,
  number: number,
  createdAt: at,
  lines: lines,
  customerName: name,
);

void main() {
  testWidgets('a named sale goes New → Making → Ready → picked up', (
    tester,
  ) async {
    final pos = TestPos();
    await pos.pump(tester, const Size(1440, 900));

    await tester.tap(find.text('Add name'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Name to call out'),
      'Ana',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Ana'), findsOneWidget);

    await tester.tap(find.text('Pasta').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italian Carbonara').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay  ·  ₱220.00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exact'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete sale'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next order'));
    await tester.pumpAndSettle();
    // The next order starts without a name.
    expect(find.text('Add name'), findsOneWidget);

    await tester.tap(find.byTooltip('Orders queue  ·  1 to make, 0 ready'));
    await tester.pumpAndSettle();
    expect(find.text('#1  ·  Ana'), findsOneWidget);
    expect(find.text('just now'), findsOneWidget);
    expect(find.text('New  ·  1'), findsOneWidget);

    await tester.tap(find.text('Start making'));
    await tester.pumpAndSettle();
    expect(find.text('Making  ·  1'), findsOneWidget);
    await tester.tap(find.text('Ready'));
    await tester.pumpAndSettle();
    expect(find.text('Call out: Ana'), findsOneWidget);

    // A wrong tap can be undone.
    await tester.tap(find.byTooltip('Move back to Making'));
    await tester.pumpAndSettle();
    expect(find.text('Call out: Ana'), findsNothing);
    await tester.tap(find.text('Ready'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Picked up'));
    await tester.pumpAndSettle();
    expect(find.text('#1  ·  Ana'), findsNothing);
    final order = (await pos.db.ordersOn(DateTime(2026, 12, 11))).single;
    expect(order.prepStage, PrepStage.done);
    expect(order.customerName, 'Ana');
  });

  testWidgets('identical drinks are grouped, stations filter, waits show', (
    tester,
  ) async {
    final pos = TestPos();
    final now = pos.now;
    await pos.db.saveOrder(
      seeded('a', 1, now.subtract(const Duration(minutes: 20)), [
        OrderLine(item: latte, variant: icedV, quantity: 2),
        OrderLine(item: pasta, variant: pastaV),
      ]).savePayLater(PayLater.tab, customerName: 'Ben'),
    );
    await pos.db.saveOrder(
      seeded('b', 2, now.subtract(const Duration(minutes: 3)), [
        OrderLine(item: latte, variant: icedV),
        OrderLine(item: latte, variant: icedV, modifiers: [oat]),
      ]).pay(
        paymentId: 'pb',
        method: PaymentMethod.cash,
        tendered: const Money.pesos(400),
        at: now,
      ),
    );
    await pos.pump(tester, const Size(1440, 900));
    await tester.tap(find.byTooltip('Orders queue  ·  2 to make, 0 ready'));
    await tester.pumpAndSettle();

    expect(find.text('20 min'), findsOneWidget);
    expect(find.text('3 min'), findsOneWidget);
    expect(find.text('Dine-in  ·  Not paid yet'), findsOneWidget);
    expect(
      find.text('3× Spanish Latte · Iced 16oz', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.text('1× Spanish Latte · Iced 16oz · Oat milk', findRichText: true),
      findsOneWidget,
    );

    await tester.tap(find.text('Kitchen'));
    await tester.pumpAndSettle();
    expect(find.text('#1  ·  Ben'), findsOneWidget);
    expect(find.text('#2'), findsNothing);
    expect(
      find.text('1× Carbonara · Regular', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('on a phone the stages are tabs', (tester) async {
    final pos = TestPos();
    await pos.db.saveOrder(
      seeded('a', 1, pos.now, [OrderLine(item: latte, variant: icedV)]),
    );
    await pos.db.setPrepStage('a', PrepStage.ready, pos.now);
    await pos.pump(tester, const Size(400, 850));
    await tester.tap(find.byTooltip('Orders queue  ·  0 to make, 1 ready'));
    await tester.pumpAndSettle();
    expect(find.text('No new orders'), findsOneWidget);
    await tester.tap(find.text('Ready (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Call out: #1'), findsOneWidget);
  });
}
