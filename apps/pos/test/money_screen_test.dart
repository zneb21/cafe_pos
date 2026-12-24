import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import 'register_flow_test.dart' show openMenu;
import 'support.dart';

const pastaV = Variant(id: 'one', name: 'Regular', price: Money.pesos(220));
const carbonara = MenuItem(
  id: 'italian-carbonara',
  name: 'Italian Carbonara',
  categoryId: 'pasta',
  variants: [pastaV],
);

Order carbonaraOrder(String id, int number, DateTime at) => Order(
  id: id,
  number: number,
  createdAt: at,
  lines: [OrderLine(item: carbonara, variant: pastaV)],
);

void main() {
  testWidgets('Money adds up the drawer, online payments and sales', (
    tester,
  ) async {
    final pos = TestPos();
    final at = DateTime(2026, 12, 11, 11);
    await pos.db.openDay(DateTime(2026, 12, 11), const Money.pesos(1000));
    await pos.db.saveOrder(
      carbonaraOrder('a', 1, at).pay(
        paymentId: 'pa',
        method: PaymentMethod.cash,
        tendered: const Money.pesos(500),
        at: at,
      ),
    );
    await pos.db.saveOrder(
      carbonaraOrder('b', 2, at).pay(
        paymentId: 'pb',
        method: PaymentMethod.gcash,
        tendered: const Money.pesos(220),
        at: at,
      ),
    );
    await pos.db.saveOrder(
      carbonaraOrder(
        'c',
        3,
        at,
      ).savePayLater(PayLater.tab, customerName: 'Ana'),
    );

    await pos.pump(tester, const Size(1440, 900));
    await openMenu(tester, 'Money');
    await tester.pumpAndSettle();

    // Float 1,000 + cash sale 220 (500 given, 280 change).
    expect(find.text('₱1,220.00'), findsOneWidget);
    expect(find.text('1 online payment is not checked yet.'), findsOneWidget);
    expect(find.text('1 payment  ·  1 not checked'), findsOneWidget);
    expect(find.text('₱660.00'), findsOneWidget); // sales
    expect(find.text('₱440.00'), findsOneWidget); // collected

    // A pay-out comes off the drawer straight away.
    await tester.tap(find.text('Pay out'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Amount'), '80');
    await tester.enterText(
      find.widgetWithText(TextField, 'Reason'),
      'Bought ice',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('₱1,140.00'), findsOneWidget);
    expect(find.text('− ₱80.00'), findsOneWidget);

    // Earlier days have no money buttons.
    await tester.tap(find.byTooltip('Day before'));
    await tester.pumpAndSettle();
    expect(find.text('Pay out'), findsNothing);
    expect(find.text('None yet.'), findsOneWidget);
  });
}
