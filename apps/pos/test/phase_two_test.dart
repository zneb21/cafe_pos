import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import 'order_flow_test.dart' show addCarbonara, payWith;
import 'support.dart';

/// Phase 2 is done when the senior/PWD scenarios pass and a new cashier
/// finishes a sale unaided. This walks a cashier through a whole table:
/// a PWD discount shared with others, a split bill and the making queue.
void main() {
  testWidgets('a cashier serves a PWD guest sharing a bill, start to finish', (
    tester,
  ) async {
    final pos = TestPos(
      signedIn: const StaffMember(
        id: 'joy',
        name: 'Joy',
        role: StaffRole.cashier,
      ),
    );
    final day = DateTime(2026, 12, 11);
    await pos.pump(tester, const Size(1280, 800));

    // Three carbonaras for three people, one of them with a PWD ID.
    await addCarbonara(tester, times: 3);
    await tester.tap(find.text('Add name'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Name to call out'),
      'Lola',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Discount'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PWD'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'PWD ID number'),
      'PWD-0912',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Name on the ID'),
      'Lola Cruz',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shared with others at the table'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More people'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply discount'));
    await tester.pumpAndSettle();

    // 440 regular + 220 → 196.43 without VAT → less 39.29 = 157.14.
    expect(find.text('Pay  ·  ₱597.14'), findsOneWidget);

    // They split it two ways: cash, then GCash.
    await tester.tap(find.text('Split'));
    await tester.pumpAndSettle();
    expect(find.text('Each pays ₱298.57'), findsOneWidget);
    await tester.tap(find.text('Pay this part  ·  ₱298.57'));
    await tester.pumpAndSettle();
    await payWith(tester, 'Cash');
    await tester.tap(find.text('Pay this part  ·  ₱298.57'));
    await tester.pumpAndSettle();
    await payWith(tester, 'GCash');
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // The kitchen makes it and calls Lola.
    await tester.tap(find.byTooltip('Orders queue  ·  1 to make, 0 ready'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start making'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ready'));
    await tester.pumpAndSettle();
    expect(find.text('Call out: Lola'), findsOneWidget);
    await tester.tap(find.text('Picked up'));
    await tester.pumpAndSettle();

    final order = (await pos.db.ordersOn(day)).single;
    expect(order.total, const Money(59714));
    expect(order.status, OrderStatus.paid);
    expect(order.prepStage, PrepStage.done);
    expect(order.staffId, 'joy');
    final d = order.discount! as StatutoryDiscount;
    expect(d.diners, 3);
    expect(d.holders.single.type, SpecialDiscountType.pwd);
    expect(d.holders.single.idNumber, 'PWD-0912');
    expect(order.bill.vatExemptSales, const Money(19643));
    expect(order.bill.specialDiscount, const Money(3929));

    final money = await pos.db.moneySummary(day);
    expect(money.sales, const Money(59714));
    expect(money.cash.expected, const Money(100000 + 29857));
    final log = await pos.db.auditLogOn(day);
    expect(log.single.action, AuditAction.discountGiven);
    expect(log.single.staffId, 'joy');
  });
}
