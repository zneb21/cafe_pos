import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import 'order_flow_test.dart' show addCarbonara, payWith;
import 'register_flow_test.dart' show openMenu;
import 'support.dart';

final day = DateTime(2026, 12, 11);

void main() {
  testWidgets('set up a table, seat guests, order, pay and clear it', (
    tester,
  ) async {
    final pos = TestPos();
    await pos.pump(tester, const Size(1440, 900));

    await openMenu(tester, 'Tables');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set up the floor plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add table'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Table name'),
      'Study 1',
    );
    await tester.tap(find.text('Study corner'));
    await tester.tap(find.byTooltip('More seats'));
    await tester.enterText(
      find.widgetWithText(TextField, 'Minimum spend (optional)'),
      '300',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('3 seats  ·  minimum ₱300.00'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('0 of 1 tables seated'), findsOneWidget);
    await tester.tap(find.text('Study 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seat and take the order'));
    await tester.pumpAndSettle();

    // Back on the register, ordering for the table.
    expect(find.widgetWithText(Chip, 'Study 1'), findsOneWidget);
    await addCarbonara(tester);
    await tester.tap(find.text('Pay  ·  ₱220.00'));
    await tester.pumpAndSettle();
    await payWith(tester, 'Cash');
    await tester.tap(find.text('Next order'));
    await tester.pumpAndSettle();
    final order = (await pos.db.ordersOn(day)).single;
    expect(order.tableId, isNotNull);
    expect(order.type, OrderType.dineIn);

    await openMenu(tester, 'Tables');
    await tester.pumpAndSettle();
    expect(find.text('1 of 1 tables seated'), findsOneWidget);
    expect(find.text('Spent ₱220.00'), findsOneWidget);
    expect(find.text('₱80.00 to minimum'), findsOneWidget);

    await tester.tap(find.text('Study 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guests left: clear the table'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 1 tables seated'), findsOneWidget);
  });

  testWidgets('two unpaid orders at a table combine into one bill', (
    tester,
  ) async {
    final pos = TestPos();
    final table = CafeTable(id: 't', name: 'Table 2', area: TableArea.indoor);
    await pos.db.saveTable(table);
    await pos.db.seat('s', 't', pos.now.subtract(const Duration(hours: 1)));
    const v = Variant(id: 'one', name: 'Regular', price: Money.pesos(220));
    const pasta = MenuItem(
      id: 'pasta',
      name: 'Carbonara',
      categoryId: 'p',
      variants: [v],
    );
    for (final (i, id) in ['a', 'b'].indexed) {
      await pos.db.saveOrder(
        Order(
          id: id,
          number: i + 1,
          createdAt: pos.now.subtract(Duration(minutes: 30 - i)),
          lines: [OrderLine(item: pasta, variant: v)],
          tableId: 't',
        ).savePayLater(PayLater.tab, customerName: 'Table 2'),
      );
    }
    await pos.pump(tester, const Size(1440, 900));
    await openMenu(tester, 'Tables');
    await tester.pumpAndSettle();
    expect(find.text('1 h 00 min'), findsOneWidget);
    expect(find.text('₱440.00 unpaid'), findsOneWidget);

    await tester.tap(find.text('Table 2'));
    await tester.pumpAndSettle();
    expect(find.text('Clear the table (₱440.00 unpaid)'), findsOneWidget);
    await tester.tap(find.text('Combine 2 unpaid orders'));
    await tester.pumpAndSettle();
    expect(find.text('2 orders are now one bill, #1.'), findsOneWidget);

    final a = (await pos.db.order('a'))!;
    final b = (await pos.db.order('b'))!;
    expect(a.total, const Money.pesos(440));
    expect(b.voidReason, 'Combined into #1');
    expect(
      (await pos.db.auditLogOn(day)).single.detail,
      'Order #2: Combined into #1',
    );
  });
}
