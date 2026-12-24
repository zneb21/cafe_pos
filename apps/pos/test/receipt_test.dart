import 'package:flutter/material.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:flutter_test/flutter_test.dart';

import 'register_flow_test.dart' show openMenu, pumpRegister;
import 'support.dart';

void main() {
  Future<void> sellCarbonara(WidgetTester tester) async {
    await tester.tap(find.text('Pasta').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italian Carbonara'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay  ·  ₱220.00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('₱500.00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete sale'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Write the receipt'));
    await tester.pumpAndSettle();
  }

  Finder numberField() =>
      find.widgetWithText(TextField, 'Booklet receipt number');

  testWidgets('the helper shows what to write and keeps the number', (
    tester,
  ) async {
    final TestPos pos = await pumpRegister(tester, const Size(1440, 900));
    await sellCarbonara(tester);

    expect(find.text('Date: Fri, Dec 11, 2026'), findsOneWidget);
    expect(find.text('Italian Carbonara'), findsOneWidget);
    expect(find.text('₱196.43'), findsOneWidget); // VATable sales
    expect(find.text('₱23.57'), findsOneWidget); // VAT
    expect(find.text('₱500.00'), findsOneWidget); // cash received
    expect(find.text('₱280.00'), findsOneWidget); // change
    expect(
      find.text('Type the number printed on the receipt.'),
      findsOneWidget,
    );

    await tester.enterText(numberField(), '0123');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Written, save the number'));
    await tester.pumpAndSettle();
    expect(find.text('Receipt No. 0123 saved.'), findsOneWidget);
    expect(find.text('Order #2'), findsOneWidget);

    final order = (await pos.db.ordersOn(DateTime(2026, 12, 11))).single;
    expect(await pos.db.receiptNumberOf(order.id), '0123');

    // The next sale suggests the next number and warns about mistakes.
    await sellCarbonara(tester);
    expect(find.text('0124'), findsOneWidget);
    expect(find.text('The last one written was 0123.'), findsOneWidget);

    await tester.enterText(numberField(), '0126');
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This skips 2 numbers after 0123. '
        'Mark the skipped ones as cancelled in the booklet.',
      ),
      findsOneWidget,
    );

    await tester.enterText(numberField(), '0123');
    await tester.pumpAndSettle();
    expect(find.text('No. 0123 is already used on order #1.'), findsOneWidget);
  });

  testWidgets('the order page shows the receipt number', (tester) async {
    await pumpRegister(tester, const Size(1440, 900));
    await sellCarbonara(tester);
    await tester.enterText(numberField(), '0500');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Written, save the number'));
    await tester.pumpAndSettle();

    await openMenu(tester, 'Orders');
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Order #1'));
    await tester.pumpAndSettle();
    expect(find.text('Receipt No. 0500'), findsOneWidget);
  });
}
