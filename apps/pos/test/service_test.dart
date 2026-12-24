import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import 'service_data.dart';
import 'support.dart';

final _day = DateTime(2026, 12, 11);

Future<void> _tap(WidgetTester tester, Finder f) async {
  // The last one is on top: what is behind a dialog comes first.
  await tester.ensureVisible(f.last);
  await tester.pumpAndSettle();
  await tester.tap(f.last);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String t) =>
    _tap(tester, find.text(t));

Future<void> _open(WidgetTester tester, String entry) async {
  await tester.tap(find.byTooltip('Menu'));
  await tester.pumpAndSettle();
  await _tapText(tester, entry);
}

Future<void> _type(WidgetTester tester, String label, String text) async {
  await tester.enterText(find.widgetWithText(TextField, label).first, text);
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

/// Puts Ana on the order by typing part of her name.
Future<void> _anaOnOrder(WidgetTester tester) async {
  await _tapText(tester, 'Add name');
  await _type(tester, 'Name to call out', 'an');
  await _tapText(tester, 'Ana Test');
}

Future<TestPos> _pump(
  WidgetTester tester, {
  Size size = const Size(1440, 900),
}) async {
  final pos = TestPos();
  await fillService(pos);
  await pos.pump(tester, size);
  return pos;
}

/// Drawer and held money agree with [cash] and [held], to the centavo.
Future<MoneySummary> _money(TestPos pos, {int? cash, int? held}) async {
  final s = await pos.db.moneySummary(_day);
  if (cash != null) expect(s.cash.expected, Money.pesos(1000 + cash));
  if (held != null) expect(s.held, Money.pesos(held));
  return s;
}

void main() {
  testWidgets('a new regular is saved only after they agree', (tester) async {
    final pos = TestPos();
    await pos.pump(tester, const Size(1440, 900));
    await _open(tester, 'Customers');
    await _tapText(tester, 'Add a regular');
    await _type(tester, 'Name', 'Ella Test');
    FilledButton save() =>
        tester.widget(find.widgetWithText(FilledButton, 'Save'));
    expect(save().onPressed, isNull);
    await _tapText(tester, 'They said yes to being saved here');
    expect(save().onPressed, isNotNull);
    await _type(tester, 'Allergies (optional)', 'Milk');
    await _tapText(tester, 'Save');
    expect(find.text('Ella Test'), findsOneWidget);
    final c = (await pos.db.customerCards()).single.customer;
    expect(c.allergies, 'Milk');
    expect(c.agreedAt, pos.now);
  });

  testWidgets('a full stamp card gives a free drink and starts again', (
    tester,
  ) async {
    final pos = await _pump(tester);
    await _anaOnOrder(tester);
    expect(find.text('Allergies: Peanuts'), findsOneWidget);
    expect(find.text('Card full: the next drink is free'), findsOneWidget);

    await _tapText(tester, 'Nahum Latte');
    await _tapText(tester, 'Add  ·  ₱175.00');
    await _tapText(tester, 'Give the free drink');
    expect(find.text('This one is free'), findsOneWidget);
    await _tapText(tester, 'Pay  ·  ₱0.00');
    expect(find.text('Nothing to pay.'), findsOneWidget);
    await _tapText(tester, 'Next order');
    expect((await pos.db.customerCard('ana'))!.stamps, 0);

    await _anaOnOrder(tester);
    await _tapText(tester, 'Nahum Latte');
    await _tapText(tester, 'Add  ·  ₱175.00');
    await _tapText(tester, 'Pay  ·  ₱175.00');
    await _tapText(tester, 'Complete sale');
    await _tapText(tester, 'Next order');

    // Ordered twice, it is her usual: one tap away.
    await _anaOnOrder(tester);
    await _tap(tester, find.textContaining('The usual: Nahum Latte'));
    await _tapText(tester, 'Pay  ·  ₱175.00');
    await _tapText(tester, 'Complete sale');
    expect((await pos.db.customerCard('ana'))!.stamps, 2);
    await _money(pos, cash: 350);
  });

  testWidgets('utang: charged, paid in part, then given up on', (tester) async {
    final pos = await _pump(tester);
    for (var i = 0; i < 2; i++) {
      await _anaOnOrder(tester);
      await _tapText(tester, 'Nahum Latte');
      await _tapText(tester, 'Add  ·  ₱175.00');
      await _tapText(tester, 'Pay later');
      await _tapText(tester, 'On their account');
      await _tapText(tester, 'Save order');
    }
    expect((await pos.db.customerCard('ana'))!.owed, const Money.pesos(350));

    // Past the limit it is not offered.
    await _anaOnOrder(tester);
    await _tap(tester, find.textContaining('The usual'));
    for (var i = 0; i < 3; i++) {
      await _tap(tester, find.byTooltip('One more'));
    }
    await _tapText(tester, 'Pay later');
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'On their account'),
    );
    expect(chip.onSelected, isNull);
    await _tapText(tester, 'Cancel');
    await _tapText(tester, 'Clear');

    // One payment covers the older order and part of the newer one.
    await _open(tester, 'Unpaid orders');
    await _tapText(tester, 'Take a payment');
    await _type(tester, 'Amount', '200');
    await _tapText(tester, 'Next');
    await _tapText(tester, 'Complete sale');
    expect(find.textContaining('₱150.00 is still owed'), findsOneWidget);
    await _money(pos, cash: 200);

    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await _tapText(tester, 'Copy a reminder');
    expect(copied, contains('₱150.00'));

    await _tap(tester, find.widgetWithText(TextButton, 'Give up on it'));
    await _tapText(tester, 'Agreed to let it go');
    await _tap(tester, find.widgetWithText(FilledButton, 'Give up on it'));
    expect((await pos.db.customerCard('ana'))!.owed, Money.zero);
    final s = await _money(pos, cash: 200);
    expect(s.sales, const Money.pesos(350));
    expect(s.writtenOff, const Money.pesos(150));
    expect(s.outstanding, Money.zero);
  });

  testWidgets('a voucher is sold, then pays with cash for the rest', (
    tester,
  ) async {
    final pos = await _pump(tester);
    await _open(tester, 'Customers');
    await _tap(tester, find.text('Gift vouchers'));
    await _tapText(tester, 'Sell a voucher');
    await _type(tester, 'Who is it for?', 'Fe');
    await _type(tester, 'Worth', '100');
    await _tapText(tester, 'Next');
    expect(find.text('Gift voucher'), findsNothing);
    await _tapText(tester, 'Take the money');
    final code = (await pos.db.heldAccountList(
      kind: HeldKind.voucher,
    )).firstWhere((v) => v.name == 'Fe').code!;
    expect(find.text(code), findsOneWidget);
    await _tapText(tester, 'Written');
    // 500 voucher and 500 cake deposit from before, and this one.
    var s = await _money(pos, cash: 100, held: 1100);
    expect(s.sales, Money.zero);
    await _back(tester);
    await _back(tester);

    await _tapText(tester, 'Nahum Latte');
    await _tapText(tester, 'Add  ·  ₱175.00');
    await _tapText(tester, 'Pay  ·  ₱175.00');
    await _tapText(tester, 'Gift voucher');
    await _type(tester, 'Code on the voucher', code.toLowerCase());
    await _tapText(tester, 'Use it');
    expect(find.text('₱75.00'), findsWidgets);
    await _tapText(tester, 'Complete sale');
    s = await _money(pos, cash: 175, held: 1000);
    expect(s.sales, const Money.pesos(175));
    expect(s.collected, const Money.pesos(75));
    expect(s.paidFromHeld, const Money.pesos(100));
  });

  testWidgets('a cake: ordered, deposit, picked up', (tester) async {
    final pos = await _pump(tester);
    await _open(tester, 'Cakes');
    expect(find.text('Today'), findsOneWidget);
    await _tapText(tester, 'Take a cake order');
    await _tapText(tester, 'Who is it for?');
    await _type(tester, 'Name', 'Gil Test');
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    await _type(tester, 'The cake', 'Mango, 9 inch');
    await _type(tester, 'Price', '1200');
    await _tapText(tester, 'Save');
    expect(find.text('Take a deposit now?'), findsOneWidget);
    await _tapText(tester, 'Next');
    await _tapText(tester, 'Take the money');
    expect(find.text('Gil Test'), findsOneWidget);
    await _money(pos, cash: 600, held: 1600);

    final card = find.ancestor(
      of: find.text('Gil Test'),
      matching: find.byType(Card),
    );
    await _tap(
      tester,
      find.descendant(of: card, matching: find.text('Pick up')),
    );
    expect(find.text('Left to pay'), findsOneWidget);
    await _tapText(tester, 'Complete sale');
    await _tapText(tester, 'Next order');
    expect(find.text('Gil Test'), findsNothing);
    final s = await _money(pos, cash: 1200, held: 1000);
    expect(s.sales, const Money.pesos(1200));
    expect(s.collected, const Money.pesos(600));
  });

  testWidgets('a cancelled cake: the deposit kept is a sale', (tester) async {
    final pos = await _pump(tester);
    await _open(tester, 'Cakes');
    await tester.tap(find.byTooltip('More').first);
    await tester.pumpAndSettle();
    await _tapText(tester, 'Cancel the cake');
    await _tapText(tester, 'They changed their mind');
    await _tap(tester, find.widgetWithText(FilledButton, 'Cancel the cake'));
    await _tapText(tester, 'Keep it');
    expect(find.text('Dee Sample'), findsNothing);
    final s = await _money(pos, cash: 0, held: 500);
    expect(s.sales, const Money.pesos(500));
    expect(s.collected, Money.zero);
  });

  testWidgets('beans sell from the register and the count follows', (
    tester,
  ) async {
    final pos = await _pump(tester);
    await _tapText(tester, 'Beans & books');
    await _tapText(tester, 'House beans 250 g');
    await _tapText(tester, 'Pay  ·  ₱420.00');
    await _tapText(tester, 'Complete sale');
    await _tapText(tester, 'Next order');
    final bag = (await pos.db.shelf()).firstWhere((s) => s.id == 'bag');
    expect(bag.left, 7);
    expect(await pos.db.prepQueue(_day), isEmpty);

    await _open(tester, 'Beans & books');
    expect(find.textContaining('Was due'), findsOneWidget);
    await _tapText(tester, 'Returned');
    expect(find.textContaining('Was due'), findsNothing);
  });

  testWidgets('Foodpanda prices, and paid in the app', (tester) async {
    final pos = await _pump(tester);
    await _open(tester, 'Settings');
    await tester.scrollUntilVisible(
      find.text('Foodpanda'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await _tapText(tester, 'Foodpanda');
    await _type(tester, 'Prices are higher by', '20');
    await _type(tester, 'The app keeps', '30');
    await _tap(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Save'),
      ),
    );
    await _back(tester);

    await _tapText(tester, 'Nahum Latte');
    await _tapText(tester, 'Add  ·  ₱175.00');
    await tester.tap(find.byTooltip('Order type'));
    await tester.pumpAndSettle();
    await _tapText(tester, 'Foodpanda');
    await _tapText(tester, 'Pay  ·  ₱210.00');
    expect(find.text('Cash'), findsNothing);
    await _tapText(tester, 'Complete sale');
    final o = (await pos.db.ordersOn(_day)).single;
    expect(o.typeLabel, 'Delivery, Foodpanda');
    expect(o.payments.single.method.feeBasisPoints, 3000);
    await _money(pos, cash: 0);
  });

  testWidgets('clocking in, a break and out', (tester) async {
    final pos = await _pump(tester);
    await _open(tester, 'Time clock');
    await _tapText(tester, 'Clock in');
    pos.now = pos.now.add(const Duration(hours: 3));
    await _tapText(tester, 'Start a break');
    pos.now = pos.now.add(const Duration(hours: 1));
    await _tapText(tester, 'Back to work');
    pos.now = pos.now.add(const Duration(hours: 5));
    await _tapText(tester, 'Clock out');
    expect(find.text('Hello, Mara'), findsOneWidget);
    expect(find.text('8 h'), findsWidgets);
    expect(await pos.db.openShifts(), isEmpty);

    // The owner corrects it, which is written in Activity.
    await _tap(tester, find.textContaining('2:00 PM to 11:00 PM'));
    await _tapText(tester, 'Remove');
    expect(find.text('Nobody clocked in on these days.'), findsOneWidget);
    final log = await pos.db.auditLogOn(_day);
    expect(log.first.action, AuditAction.hoursChanged);
  });

  testWidgets('their record can be saved, and they can be removed', (
    tester,
  ) async {
    final pos = await _pump(tester);
    await _open(tester, 'Customers');
    await _tapText(tester, 'Ben Sample');
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await _tapText(tester, 'Save all we keep about them');
    expect(
      utf8.decode(pos.files.saved.values.single),
      contains('keeps about Ben Sample'),
    );
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await _tapText(tester, 'Remove them');
    await _tapText(tester, 'Remove');
    expect(find.text('Ben Sample'), findsNothing);
    expect(await pos.db.customerCards(), hasLength(1));
    final log = await pos.db.auditLogOn(_day);
    expect(log.map((e) => e.detail).join(), isNot(contains('Ben')));
  });
}
