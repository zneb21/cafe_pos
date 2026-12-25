import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_pos/features/staff/staff_gate.dart';

import 'register_flow_test.dart' show openMenu;
import 'support.dart';

Future<void> typePin(WidgetTester tester, String label, String pin) async {
  await tester.enterText(find.widgetWithText(TextField, label), pin);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new install sets up the owner first', (tester) async {
    final pos = TestPos(signedIn: null, openDay: false);
    await pos.pump(tester, const Size(1440, 900));

    expect(find.text('Welcome to Café Nahum'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Your name'), 'Mara');
    await typePin(tester, 'PIN (4 to 6 digits)', '2580');
    await typePin(tester, 'PIN again', '2581');
    expect(find.text('The PINs are different.'), findsOneWidget);
    await typePin(tester, 'PIN again', '2580');
    await tester.tap(find.text('Start using Café Nahum'));
    await tester.pumpAndSettle();

    // Signed in straight away; next comes opening the day.
    expect(find.text('Open the day'), findsOneWidget);
    final owner = (await pos.db.staff()).single;
    expect(owner.role, StaffRole.owner);
    expect((await pos.db.staffPin(owner.id))!.matches('2580'), isTrue);
  });

  testWidgets('locking needs the right PIN to get back in', (tester) async {
    final pos = TestPos();
    await pos.pump(tester, const Size(1440, 900));
    await openMenu(tester, 'Lock');
    await tester.pumpAndSettle();

    // With one person, their name is already picked.
    expect(find.text('Hi, Mara!'), findsOneWidget);
    expect(find.text('Nahum Latte'), findsNothing);
    await typePin(tester, 'PIN', '9999');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('That PIN is not right. Try again.'), findsOneWidget);

    await typePin(tester, 'PIN', TestPos.pin);
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Nahum Latte'), findsOneWidget);
    expect(pos.db, isNotNull);
  });

  testWidgets('the register locks itself when left alone', (tester) async {
    await TestPos().pump(tester, const Size(1440, 900));
    expect(find.text('Nahum Latte'), findsOneWidget);
    await tester.pump(idleLock - const Duration(seconds: 1));
    expect(find.text('Nahum Latte'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Hi, Mara!'), findsOneWidget);
  });

  testWidgets('the owner adds a cashier who cannot see the money', (
    tester,
  ) async {
    final pos = TestPos();
    await pos.pump(tester, const Size(1440, 900));
    await openMenu(tester, 'Staff');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add staff'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Jo');
    await typePin(tester, 'PIN (4 to 6 digits)', '1111');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Cashier'), findsOneWidget);

    // The only owner cannot be turned off or demoted.
    await tester.tap(find.text('Mara'));
    await tester.pumpAndSettle();
    expect(find.text('The only owner always can.'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    await openMenu(tester, 'Lock');
    await tester.pumpAndSettle();
    expect(find.text('Who\'s on the register?'), findsOneWidget);
    await tester.tap(find.text('Jo'));
    await tester.pumpAndSettle();
    await typePin(tester, 'PIN', '1111');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    // Jo is new, so the short tour shows first.
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('Jo  ·  Cashier'), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Money'), findsNothing);
    expect(find.text('Close the day'), findsNothing);
    expect(find.text('Staff'), findsNothing);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    // A sale records who made it.
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italian Carbonara'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay  ·  ₱220.00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete sale'));
    await tester.pumpAndSettle();
    final order = (await pos.db.ordersOn(DateTime(2026, 12, 11))).single;
    final jo = (await pos.db.staff()).firstWhere((m) => m.name == 'Jo');
    expect(order.staffId, jo.id);
    expect(order.payments.single.staffId, jo.id);
  });
}
