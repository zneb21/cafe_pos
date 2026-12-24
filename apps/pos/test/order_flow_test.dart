import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import 'register_flow_test.dart' show pumpRegister;

final day = DateTime(2026, 12, 11);

Future<void> addCarbonara(WidgetTester tester, {int times = 1}) async {
  await tester.tap(find.text('Pasta').first);
  await tester.pumpAndSettle();
  for (var i = 0; i < times; i++) {
    await tester.tap(find.text('Italian Carbonara').first);
    await tester.pumpAndSettle();
  }
}

Future<void> payWith(WidgetTester tester, String method) async {
  if (method == 'Cash') {
    await tester.tap(find.text('Exact'));
  } else {
    await tester.tap(find.widgetWithText(ChoiceChip, method));
  }
  await tester.pumpAndSettle();
  await tester.tap(find.text('Complete sale'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the order type is chosen at the register and saved', (
    tester,
  ) async {
    final pos = await pumpRegister(tester, const Size(1440, 900));
    expect(find.text('Dine-in'), findsOneWidget);
    await tester.tap(find.byTooltip('Order type'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take-out').last);
    await tester.pumpAndSettle();
    await addCarbonara(tester);
    await tester.tap(find.text('Pay  ·  ₱220.00'));
    await tester.pumpAndSettle();
    await payWith(tester, 'Cash');
    expect((await pos.db.ordersOn(day)).single.type, OrderType.takeOut);
  });

  testWidgets('items are added to a saved order, keeping its number', (
    tester,
  ) async {
    final pos = await pumpRegister(tester, const Size(1440, 900));
    await addCarbonara(tester);
    await tester.tap(find.text('Pay later'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Customer name'),
      'Ana',
    );
    await tester.pump();
    await tester.tap(find.text('Save order'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Unpaid orders  ·  ₱220.00'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More for order #1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add items'));
    await tester.pumpAndSettle();

    expect(find.text('Adding to #1'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
    await addCarbonara(tester);
    // Let the "saved" notice from before go away first.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final orders = await pos.db.ordersOn(day);
    expect(orders, hasLength(1));
    expect(orders.single.number, 1);
    expect(orders.single.total, const Money.pesos(440));
    expect(orders.single.customerName, 'Ana');
    expect(find.text('Order #2'), findsOneWidget);
  });

  testWidgets('a bill split equally is paid part by part, cash then GCash', (
    tester,
  ) async {
    final pos = await pumpRegister(tester, const Size(1440, 900));
    await addCarbonara(tester, times: 2);
    await tester.tap(find.text('Split'));
    await tester.pumpAndSettle();

    expect(find.text('Split order #1'), findsOneWidget);
    expect(find.text('Each pays ₱220.00'), findsOneWidget);
    await tester.tap(find.text('Pay this part  ·  ₱220.00'));
    await tester.pumpAndSettle();
    await payWith(tester, 'Cash');
    expect(find.text('Part paid. ₱220.00 left.'), findsOneWidget);

    await tester.tap(find.text('Pay this part  ·  ₱220.00'));
    await tester.pumpAndSettle();
    await payWith(tester, 'GCash');
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final order = (await pos.db.ordersOn(day)).single;
    expect(order.status, OrderStatus.paid);
    expect(order.payments.map((p) => p.method.id), ['cash', 'gcash']);
    expect(order.payments.map((p) => p.amount), [
      const Money.pesos(220),
      const Money.pesos(220),
    ]);
    // Back on the register with an empty order.
    expect(find.text('Add items to start'), findsOneWidget);
  });

  testWidgets('a part can be chosen by item', (tester) async {
    final pos = await pumpRegister(tester, const Size(1440, 900));
    await addCarbonara(tester);
    await tester.tap(find.text('Nahum House Blends').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nahum Latte'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add  ·  ₱175.00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Split'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('By item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1× Nahum Latte'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay this part  ·  ₱175.00'));
    await tester.pumpAndSettle();
    await payWith(tester, 'Cash');
    expect(find.text('Part paid. ₱220.00 left.'), findsOneWidget);
    expect((await pos.db.ordersOn(day)).single.status, OrderStatus.partlyPaid);
  });
}
