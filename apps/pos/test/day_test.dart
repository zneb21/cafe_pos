import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import 'money_screen_test.dart' show carbonaraOrder;
import 'register_flow_test.dart' show openMenu;
import 'support.dart';

void main() {
  testWidgets('the day opens with the starting cash, suggesting the last', (
    tester,
  ) async {
    final pos = TestPos(openDay: false);
    await pos.db.openDay(DateTime(2026, 12, 10), const Money.pesos(800));
    await pos.db.closeDay(
      DateTime(2026, 12, 10),
      counted: const Money.pesos(800),
    );
    await pos.pump(tester, const Size(1440, 900));

    expect(find.text('Good afternoon!'), findsOneWidget);
    expect(find.text('Last time you started with ₱800.00.'), findsOneWidget);
    expect(find.text('Nahum Latte'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextField, 'Starting cash'),
      '1500',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open the day'));
    await tester.pumpAndSettle();

    expect(find.text('Nahum Latte'), findsOneWidget);
    final day = (await pos.db.day(DateTime(2026, 12, 11)))!;
    expect(day.float, 150000);
  });

  testWidgets('closing: tabs, online check, blind count, then reopen', (
    tester,
  ) async {
    final pos = TestPos();
    final at = DateTime(2026, 12, 11, 11);
    await pos.db.openDay(DateTime(2026, 12, 11), const Money.pesos(1000));
    await pos.db.saveOrder(
      carbonaraOrder('a', 1, at).pay(
        paymentId: 'pa',
        method: PaymentMethod.cash,
        tendered: const Money.pesos(220),
        at: at,
      ),
    );
    await pos.db.saveOrder(
      carbonaraOrder('b', 2, at).pay(
        paymentId: 'pb',
        method: PaymentMethod.gcash,
        tendered: const Money.pesos(220),
        at: at,
        reference: '4410',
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

    await openMenu(tester, 'Close the day');
    await tester.pumpAndSettle();

    // 1. Open tabs need a decision.
    expect(find.text('Ana  ·  Order #3'), findsOneWidget);
    final next = find.widgetWithText(FilledButton, 'Next');
    expect(tester.widget<FilledButton>(next).onPressed, isNull);
    await tester.tap(find.text('Keep the rest as unpaid'));
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();

    // 2. Online payments to find in the wallet app.
    expect(find.text('₱220.00  ·  GCash'), findsOneWidget);
    expect(find.text('Order #2  ·  11:00 AM  ·  Ref 4410'), findsOneWidget);
    await tester.tap(find.text('Found it'));
    await tester.pumpAndSettle();
    expect(find.text('Every online payment has been checked.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Next'));
    await tester.pumpAndSettle();

    // 3. Blind count: the expected amount is not shown yet.
    expect(find.text('₱1,220.00'), findsNothing);
    await tester.enterText(
      find.widgetWithText(TextField, 'Cash counted'),
      '1200',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('See the result'));
    await tester.pumpAndSettle();

    // 4. The result.
    expect(find.text('Short by ₱20.00.'), findsOneWidget);
    expect(find.text('₱1,220.00'), findsOneWidget);
    expect(find.text('−₱20.00'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Note (optional)'),
      'Gave too much change?',
    );
    await tester.tap(find.text('Close the day'));
    await tester.pumpAndSettle();
    expect(find.text('Salamat, Nahuman!'), findsOneWidget);
    expect(find.text('Nahum 1:7'), findsOneWidget);

    final day = (await pos.db.day(DateTime(2026, 12, 11)))!;
    expect(day.countedCash, 120000);
    expect(day.closingNote, 'Gave too much change?');

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Today is closed'), findsOneWidget);
    expect(find.text('Nahum Latte'), findsNothing);

    // Reports, backups and the time clock are still there, but nothing
    // that would change what was counted.
    await tester.tap(find.text('Open the menu'));
    await tester.pumpAndSettle();
    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Time clock'), findsOneWidget);
    expect(find.text('Backups'), findsOneWidget);
    for (final gone in ['Orders', 'Customers', 'Expenses', 'Close the day']) {
      expect(find.text(gone), findsNothing);
    }
    await tester.tap(find.text('Money'));
    await tester.pumpAndSettle();
    expect(find.text('should have been there'), findsOneWidget);
    expect(find.text('Pay out'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    // Then the list of places.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reopen the day'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reopen'));
    await tester.pumpAndSettle();
    expect(find.text('Nahum Latte'), findsOneWidget);
  });

  testWidgets('with nothing to resolve, closing goes straight to the count', (
    tester,
  ) async {
    final pos = TestPos();
    await pos.pump(tester, const Size(400, 860));
    await openMenu(tester, 'Close the day');
    await tester.pumpAndSettle();
    expect(find.text('Everyone has paid. Nice.'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Cash counted'),
      '1000',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('See the result'));
    await tester.pumpAndSettle();
    expect(find.text('Exactly right.'), findsOneWidget);
  });
}
