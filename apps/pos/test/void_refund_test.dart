import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import 'money_screen_test.dart' show carbonaraOrder;
import 'register_flow_test.dart' show openMenu;
import 'support.dart';

const cashier = StaffMember(id: 'joy', name: 'Joy', role: StaffRole.cashier);
final at = DateTime(2026, 12, 11, 11);
final day = DateTime(2026, 12, 11);

Future<void> seedSplitOrder(TestPos pos) => pos.db.saveOrder(
  carbonaraOrder('a', 1, at)
      .pay(
        paymentId: 'pa',
        method: PaymentMethod.cash,
        tendered: const Money.pesos(200),
        at: at,
      )
      .pay(
        paymentId: 'pb',
        method: PaymentMethod.gcash,
        tendered: const Money.pesos(20),
        at: at,
      ),
);

Future<void> openOrder(WidgetTester tester) async {
  await openMenu(tester, 'Orders');
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining('Order #1'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('an owner refunds part of a sale by the method paid', (
    tester,
  ) async {
    final pos = TestPos();
    await seedSplitOrder(pos);
    await pos.pump(tester, const Size(1280, 900));
    await openOrder(tester);

    await tester.tap(find.text('Refund'));
    await tester.pumpAndSettle();
    final refund = find.widgetWithText(FilledButton, 'Refund');
    await tester.tap(find.text('GCash  ·  up to ₱20.00'));
    await tester.enterText(
      find.widgetWithText(TextField, 'Amount to give back'),
      '25',
    );
    await tester.pumpAndSettle();
    expect(find.text('Only ₱20.00 was paid by GCash'), findsOneWidget);
    await tester.tap(find.text('Cash  ·  up to ₱200.00'));
    await tester.tap(find.text('Spilled or damaged'));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(refund).onPressed, isNotNull);
    await tester.tap(refund);
    await tester.pumpAndSettle();

    expect(find.text('Give back ₱25.00 by Cash.'), findsOneWidget);
    expect(find.text('₱25.00 by Cash'), findsOneWidget);

    final order = (await pos.db.order('a'))!;
    expect(order.refunded, const Money.pesos(25));
    expect(order.refunds.single.staffId, 'owner');
    final money = await pos.db.moneySummary(day);
    expect(money.cash.expected, const Money.pesos(1000 + 200 - 25));
    final log = await pos.db.auditLogOn(day);
    expect(log.single.action, AuditAction.refundGiven);
    expect(log.single.detail, 'Order #1, by Cash: Spilled or damaged');
  });

  testWidgets('a cashier voids a paid order with just a reason', (
    tester,
  ) async {
    final pos = TestPos(signedIn: cashier);
    await seedSplitOrder(pos);
    await pos.pump(tester, const Size(1280, 900));

    // Cashiers do not see the Activity screen.
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('Activity'), findsNothing);
    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Order #1'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Void order'));
    await tester.pumpAndSettle();
    expect(find.text('Give the customer back:'), findsOneWidget);
    final confirm = find.widgetWithText(FilledButton, 'Void order');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.tap(find.text('Made by mistake'));
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.text('Order #1 is voided.'), findsOneWidget);
    expect(find.text('Void order'), findsNothing);

    final order = (await pos.db.order('a'))!;
    expect(order.voidReason, 'Made by mistake');
    expect(order.netPaid, Money.zero);
    expect(order.refunds.every((r) => r.staffId == 'joy'), isTrue);

    final log = await pos.db.auditLogOn(day);
    expect(log.single.action, AuditAction.orderVoided);
    expect(log.single.staffId, 'joy');
    expect(log.single.detail, 'Order #1: Made by mistake. Gave back ₱220.00');
    final money = await pos.db.moneySummary(day);
    expect(money.sales, Money.zero);
    expect(money.cash.expected, const Money.pesos(1000));
  });

  testWidgets('the owner sees voids, discounts and wrong PINs in Activity', (
    tester,
  ) async {
    final pos = TestPos();
    await pos.db.addStaff(cashier, PinHash.create('5555'));
    await pos.db.addAudit(
      AuditEntry(
        at: at,
        action: AuditAction.orderVoided,
        detail: 'Order #4: Made by mistake',
        staffId: 'joy',
        orderId: 'x',
        amount: const Money.pesos(175),
      ),
    );
    await pos.db.addAudit(
      AuditEntry(
        at: at.subtract(const Duration(hours: 1)),
        action: AuditAction.wrongPin,
        detail: 'Joy, signing in',
      ),
    );
    await pos.pump(tester, const Size(1280, 900));
    await openMenu(tester, 'Activity');
    await tester.pumpAndSettle();

    expect(find.text('Voided an order'), findsOneWidget);
    expect(
      find.text('Order #4: Made by mistake\n11:00 AM  ·  Joy'),
      findsOneWidget,
    );
    expect(find.text('₱175.00'), findsOneWidget);
    expect(find.text('Wrong password'), findsOneWidget);

    await tester.tap(find.byTooltip('Day before'));
    await tester.pumpAndSettle();
    expect(find.textContaining('A quiet day'), findsOneWidget);
  });
}
