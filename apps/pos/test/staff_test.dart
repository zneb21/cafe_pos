import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_pos/features/staff/staff_gate.dart';

import 'register_flow_test.dart' show openMenu;
import 'support.dart';

void main() {
  testWidgets('a new install asks for a password first', (tester) async {
    final pos = TestPos(signedIn: null, openDay: false);
    await pos.pump(tester, const Size(1440, 900));

    expect(find.text('Choose a password'), findsOneWidget);
    await typeCode(tester, '2580');
    expect(find.text('Type it again'), findsOneWidget);
    await typeCode(tester, '2581');
    expect(find.text('Those were different. Start again.'), findsOneWidget);
    await typeCode(tester, '2580');
    await typeCode(tester, '2580');

    // Signed in straight away; next comes opening the day.
    expect(find.text('Open the day'), findsOneWidget);
    final owner = (await pos.db.staff()).single;
    expect(owner.role, StaffRole.owner);
    expect((await pos.db.staffPin(owner.id))!.matches('2580'), isTrue);
  });

  testWidgets('locking needs the password to get back in', (tester) async {
    final pos = TestPos();
    await pos.pump(tester, const Size(1440, 900));
    await openMenu(tester, 'Lock');
    await tester.pumpAndSettle();

    expect(find.text('Enter the password'), findsOneWidget);
    expect(find.text('Nahum Latte'), findsNothing);
    await typeCode(tester, '9999');
    expect(find.text('That password is not right.'), findsOneWidget);

    await typeCode(tester, TestPos.pin);
    expect(find.text('Nahum Latte'), findsOneWidget);
    expect(pos.db, isNotNull);
  });

  testWidgets('the password can be typed on a keyboard, and corrected', (
    tester,
  ) async {
    await TestPos().pump(tester, const Size(1440, 900));
    await openMenu(tester, 'Lock');
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1, character: '1');
    await tester.sendKeyEvent(LogicalKeyboardKey.numpad9, character: '9');
    await tester.pump();
    expect(find.bySemanticsLabel('2 of 4 digits typed'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit9, character: '9');
    await tester.pump();
    await tester.tap(find.text('Delete'));
    await tester.pump();
    await typeCode(tester, '234');
    expect(find.text('Nahum Latte'), findsOneWidget);
  });

  testWidgets('the passcode screen fits every screen, even with large text', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final size in const [
      Size(360, 640),
      Size(740, 360),
      Size(1280, 800),
    ]) {
      final pos = TestPos(signedIn: null, openDay: false);
      await pos.pump(tester, size);
      expect(tester.takeException(), isNull, reason: '$size');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the register locks itself when left alone', (tester) async {
    await TestPos().pump(tester, const Size(1440, 900));
    expect(find.text('Nahum Latte'), findsOneWidget);
    await tester.pump(idleLock - const Duration(seconds: 1));
    expect(find.text('Nahum Latte'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Enter the password'), findsOneWidget);
  });

  testWidgets('one password for everyone, however many work here', (
    tester,
  ) async {
    final pos = TestPos();
    await pos.db.addStaff(
      const StaffMember(id: 'joy', name: 'Joy', role: StaffRole.cashier),
      PinHash.create('5555'),
    );
    await pos.pump(tester, const Size(1440, 900));
    await openMenu(tester, 'Lock');
    await tester.pumpAndSettle();

    // No names to pick, and an older personal PIN no longer opens it.
    expect(find.text('Joy'), findsNothing);
    await typeCode(tester, '5555');
    expect(find.text('That password is not right.'), findsOneWidget);
    await typeCode(tester, TestPos.pin);
    expect(find.text('Nahum Latte'), findsOneWidget);
  });

  testWidgets('the password is changed in Settings', (tester) async {
    final pos = TestPos();
    await pos.pump(tester, const Size(1440, 900));
    await openMenu(tester, 'Settings');
    await tester.pumpAndSettle();
    final change = find.text('Change the password');
    await tester.scrollUntilVisible(
      change,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(change);
    await tester.pumpAndSettle();

    await typeCode(tester, '9999');
    expect(find.text('That is not the password now.'), findsOneWidget);
    await typeCode(tester, TestPos.pin);
    expect(find.text('New password'), findsOneWidget);
    await typeCode(tester, '4321');
    await typeCode(tester, '4322');
    expect(find.text('Those were different. Start again.'), findsOneWidget);
    expect((await pos.db.staffPin('owner'))!.matches(TestPos.pin), isTrue);
    await typeCode(tester, '4321');
    await typeCode(tester, '4321');
    expect(find.text('Password changed.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await openMenu(tester, 'Lock');
    await tester.pumpAndSettle();
    await typeCode(tester, TestPos.pin);
    expect(find.text('That password is not right.'), findsOneWidget);
    await typeCode(tester, '4321');
    expect(find.text('Nahum Latte'), findsOneWidget);
  });

  testWidgets('someone added to the staff clocks in by name', (tester) async {
    final pos = TestPos();
    await pos.pump(tester, const Size(1440, 900));
    await openMenu(tester, 'Staff');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add staff'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Jo');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Works here'), findsOneWidget);

    // Whoever the password belongs to can be renamed, never turned off.
    await tester.tap(find.text('Mara'));
    await tester.pumpAndSettle();
    expect(find.byType(SwitchListTile), findsNothing);
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Maria');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Maria'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    final jo = (await pos.db.staff()).firstWhere((m) => m.name == 'Jo');
    expect((await pos.db.staffPin(jo.id))!.matches('0000'), isFalse);
    await openMenu(tester, 'Time clock');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clock in'));
    await tester.pumpAndSettle();
    expect(find.text('Jo is at work'), findsOneWidget);
    expect((await pos.db.openShifts()).single.staffId, jo.id);
  });
}
