import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_pos/features/history/history_providers.dart';

import 'money_screen_test.dart' show carbonaraOrder;
import 'register_flow_test.dart' show openMenu;
import 'support.dart';

void main() {
  final at = DateTime(2026, 12, 11, 11);

  Future<TestPos> seeded(WidgetTester tester) async {
    final pos = TestPos();
    await pos.db.saveOrder(
      carbonaraOrder('a', 1, at).pay(
        paymentId: 'pa',
        method: PaymentMethod.cash,
        tendered: const Money.pesos(500),
        at: at,
      ),
    );
    await pos.db.saveOrder(
      carbonaraOrder('b', 2, at.add(const Duration(minutes: 5))).pay(
        paymentId: 'pb',
        method: PaymentMethod.gcash,
        tendered: const Money.pesos(220),
        at: at.add(const Duration(minutes: 5)),
      ),
    );
    await pos.db.saveOrder(
      carbonaraOrder(
        'c',
        3,
        at.add(const Duration(minutes: 9)),
      ).savePayLater(PayLater.tab, customerName: 'Ana'),
    );
    await pos.pump(tester, const Size(1440, 900));
    await openMenu(tester, 'Orders');
    await tester.pumpAndSettle();
    return pos;
  }

  test('search matches number, name, item and amount', () {
    final order = carbonaraOrder(
      'x',
      12,
      at,
    ).savePayLater(PayLater.tab, customerName: 'Ana Cruz');
    for (final q in ['12', '#12', 'ana', 'carbo', '220', '₱220.00', '']) {
      expect(matchesQuery(order, q), isTrue, reason: q);
    }
    for (final q in ['13', 'ben', '221']) {
      expect(matchesQuery(order, q), isFalse, reason: q);
    }
  });

  testWidgets('orders show newest first and can be searched', (tester) async {
    await seeded(tester);
    expect(find.text('Order #3  ·  11:09 AM  ·  Ana'), findsOneWidget);
    expect(find.text('Paid  ·  Cash'), findsOneWidget);
    expect(find.text('Paid  ·  GCash'), findsOneWidget);
    // On the order, and in the bar.
    expect(find.text('Unpaid'), findsNWidgets(2));
    final top = tester.getTopLeft(find.textContaining('Order #3'));
    final bottom = tester.getTopLeft(find.textContaining('Order #1'));
    expect(top.dy, lessThan(bottom.dy));

    await tester.enterText(find.byType(SearchBar), 'ana');
    await tester.pumpAndSettle();
    expect(find.textContaining('Order #1'), findsNothing);
    expect(find.textContaining('Order #3'), findsOneWidget);

    await tester.enterText(find.byType(SearchBar), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No orders match “zzz”'), findsOneWidget);

    await tester.tap(find.byTooltip('Day before'));
    await tester.pumpAndSettle();
    expect(find.text('No orders on this day'), findsOneWidget);
  });

  testWidgets('an unpaid order can be paid from its page', (tester) async {
    final pos = await seeded(tester);
    await tester.tap(find.textContaining('Order #3'));
    await tester.pumpAndSettle();
    // On the order, and in the bar.
    expect(find.text('Unpaid'), findsNWidgets(2));
    await tester.tap(find.text('Pay  ·  ₱220.00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete sale'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Paid  ·  Cash'), findsOneWidget);
    expect((await pos.db.order('c'))!.status, OrderStatus.paid);
  });

  testWidgets('a receipt photo can be added to a past payment', (tester) async {
    final pos = await seeded(tester);
    await tester.tap(find.textContaining('Order #2'));
    await tester.pumpAndSettle();
    expect(find.text('₱220.00 by GCash'), findsOneWidget);
    await tester.tap(find.text('Add receipt photo'));
    await tester.pumpAndSettle();
    expect(find.text('Add another'), findsOneWidget);
    expect(pos.photos.files, hasLength(1));
    expect(await pos.db.paymentPhotoEntries(orderId: 'b'), hasLength(1));

    await tester.tap(find.text('Found it in the GCash app'));
    await tester.pumpAndSettle();
    expect(find.text('Checked in the GCash app'), findsOneWidget);
    expect((await pos.db.uncheckedPayments(DateTime(2026, 12, 11))), isEmpty);
  });
}
