import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import 'register_flow_test.dart' show pumpRegister;

void main() {
  Future<void> addCarbonara(WidgetTester tester, {int times = 1}) async {
    await tester.tap(find.text('Pasta').first);
    await tester.pumpAndSettle();
    for (var i = 0; i < times; i++) {
      await tester.tap(find.text('Italian Carbonara').first);
      await tester.pumpAndSettle();
    }
  }

  Future<void> fillHolder(WidgetTester tester, String id, String name) async {
    await tester.enterText(
      find.widgetWithText(TextField, 'ID number (optional)'),
      id,
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Name (optional)'),
      name,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a senior discount with ID is applied, paid and written', (
    tester,
  ) async {
    final pos = await pumpRegister(tester, const Size(1440, 900));
    await addCarbonara(tester);

    await tester.tap(find.text('Discount'));
    await tester.pumpAndSettle();
    final apply = find.widgetWithText(FilledButton, 'Apply discount');
    await fillHolder(tester, 'SC-0457', 'Remedios Cruz');
    // 220 → 196.43 without VAT → less 39.29 = 157.14.
    expect(find.text('₱157.14'), findsOneWidget);
    await tester.tap(apply);
    await tester.pumpAndSettle();

    expect(find.text('Discount: SC'), findsOneWidget);
    expect(find.text('Less: VAT exemption'), findsOneWidget);
    expect(find.text('−₱39.29'), findsOneWidget);
    expect(find.text('Pay  ·  ₱157.14'), findsOneWidget);

    await tester.tap(find.text('Pay  ·  ₱157.14'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('₱200.00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete sale'));
    await tester.pumpAndSettle();
    expect(find.text('₱42.86'), findsOneWidget); // change

    final order = (await pos.db.ordersOn(DateTime(2026, 12, 11))).single;
    expect(order.total, const Money(15714));
    final d = order.discount! as StatutoryDiscount;
    expect(d.holders.single.idNumber, 'SC-0457');
    final log = await pos.db.auditLogOn(DateTime(2026, 12, 11));
    expect(log.single.action, AuditAction.discountGiven);
    expect(log.single.detail, 'Order #1: SC ID No. SC-0457  ·  Remedios Cruz');
    expect(log.single.amount, const Money(6286));

    await tester.tap(find.text('Write the receipt'));
    await tester.pumpAndSettle();
    expect(find.text('SC ID No. SC-0457  ·  Remedios Cruz'), findsOneWidget);
    expect(find.text('VAT-exempt sales'), findsOneWidget);
    expect(find.text('Less: 20% discount'), findsOneWidget);
  });

  testWidgets('one senior sharing with three others', (tester) async {
    await pumpRegister(tester, const Size(1440, 900));
    await addCarbonara(tester, times: 4);
    expect(find.text('Pay  ·  ₱880.00'), findsOneWidget);
    await tester.tap(find.text('Discount'));
    await tester.pumpAndSettle();
    await fillHolder(tester, 'SC-1', 'Lola');
    await tester.tap(find.text('Shared with others at the table'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More people'));
    await tester.tap(find.byTooltip('More people'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply discount'));
    await tester.pumpAndSettle();
    // 660 regular + 220 → 157.14.
    expect(find.text('Pay  ·  ₱817.14'), findsOneWidget);
  });

  testWidgets('a promo needs only how much, and can be removed', (
    tester,
  ) async {
    await pumpRegister(tester, const Size(1440, 900));
    await addCarbonara(tester);
    await tester.tap(find.text('Discount'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Promo / other'));
    await tester.pumpAndSettle();
    final apply = find.widgetWithText(FilledButton, 'Apply discount');
    expect(tester.widget<FilledButton>(apply).onPressed, isNull);
    await tester.tap(find.text('10%'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply discount'));
    await tester.pumpAndSettle();
    expect(find.text('Discount: Promo'), findsOneWidget);
    expect(find.text('Pay  ·  ₱198.00'), findsOneWidget);

    await tester.tap(find.text('Discount: Promo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove discount'));
    await tester.pumpAndSettle();
    expect(find.text('Pay  ·  ₱220.00'), findsOneWidget);
  });

  testWidgets('a senior discount goes through without ID or name', (
    tester,
  ) async {
    final pos = await pumpRegister(tester, const Size(1180, 820));
    await addCarbonara(tester);
    await tester.tap(find.text('Discount'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply discount'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay  ·  ₱157.14'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete sale'));
    await tester.pumpAndSettle();
    // Read back from the database as well.
    final order = (await pos.db.ordersOn(DateTime(2026, 12, 11))).single;
    expect(order.total, const Money(15714));
    final holder = (order.discount! as StatutoryDiscount).holders.single;
    expect((holder.idNumber, holder.name), ('', ''));
  });
}
