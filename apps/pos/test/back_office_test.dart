import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_pos/features/day/day_providers.dart';
import 'package:nahum_pos/features/register/register_screen.dart';

import 'order_flow_test.dart' show addCarbonara, payWith;
import 'register_flow_test.dart' show openMenu;
import 'staff_test.dart' show typePin;
import 'support.dart';

final day = DateTime(2026, 12, 11);

/// A 1×1 PNG, for QR code pictures.
final png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

/// The bundled menu with [change] applied, saved as the café's menu.
Future<void> seedMenu(
  TestPos pos,
  void Function(Map<String, Object?> item) change, {
  String itemId = 'italian-carbonara',
}) async {
  final json =
      jsonDecode(File('assets/data/menu.json').readAsStringSync())
          as Map<String, Object?>;
  for (final c in json['categories']! as List) {
    for (final i in (c as Map)['items'] as List) {
      if ((i as Map)['id'] == itemId) change(i.cast<String, Object?>());
    }
  }
  await pos.db.saveMenuJson(jsonEncode(json), pos.now);
}

/// Lets real file work (backups) finish, then redraws. While it runs the
/// screen shows a moving progress bar, so frames are pumped one at a time:
/// settling would fast-forward the clock into the idle lock.
Future<void> settleFiles(WidgetTester tester) async {
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    if (find.byType(LinearProgressIndicator).evaluate().isEmpty) break;
  }
  await tester.pumpAndSettle();
}

void main() {
  group('menu', () {
    testWidgets('a new price shows on the register at once', (tester) async {
      final pos = TestPos();
      await pos.pump(tester, const Size(1440, 900));
      await openMenu(tester, 'Menu');
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Italian Carbonara'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Italian Carbonara'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Price 1'), '250');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      await addCarbonara(tester);
      expect(find.text('Pay  ·  ₱250.00'), findsOneWidget);
      expect(await pos.db.menuJson(), contains('"price":25000'));
    });

    testWidgets('a sold-out item cannot be added until the next day', (
      tester,
    ) async {
      final pos = TestPos();
      await pos.pump(tester, const Size(1440, 900));
      await tester.tap(find.text('Pasta').first);
      await tester.pumpAndSettle();
      await tester.longPress(find.text('Italian Carbonara'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sold out today'));
      await tester.pumpAndSettle();

      expect(find.text('Sold out'), findsOneWidget);
      await tester.tap(find.text('Italian Carbonara'));
      await tester.pumpAndSettle();
      expect(find.text('Pay  ·  ₱220.00'), findsNothing);

      // Opening the next day puts it back on sale.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(RegisterScreen)),
      );
      await container.read(dayActionsProvider).open(const Money.pesos(1000));
      await tester.pumpAndSettle();
      expect(find.text('Sold out'), findsNothing);
      expect(find.text('220'), findsOneWidget);
    });

    testWidgets('the owner\'s suggestion is one tap away, never in the way', (
      tester,
    ) async {
      final pos = TestPos();
      await seedMenu(pos, (i) => i['upsellItemId'] = 'spamsilog');
      await pos.pump(tester, const Size(1440, 900));
      await addCarbonara(tester);
      expect(find.text('Add Spamsilog, ₱99.00?'), findsOneWidget);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Pay  ·  ₱319.00'), findsOneWidget);
    });
  });

  testWidgets(
    'an expense from the drawer lowers the cash; removing is logged',
    (tester) async {
      final pos = TestPos();
      await pos.pump(tester, const Size(1440, 900));
      await openMenu(tester, 'Expenses');
      await tester.pumpAndSettle();
      expect(find.text('No expenses this day'), findsOneWidget);

      await tester.tap(find.text('Add expense'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supplies'));
      await tester.enterText(
        find.widgetWithText(TextField, 'What was it for?'),
        'Paper cups',
      );
      await tester.enterText(find.widgetWithText(TextField, 'Amount'), '150');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save expense'));
      await tester.pumpAndSettle();

      expect(find.text('Paper cups'), findsOneWidget);
      expect(find.text('₱150.00 of it from the cash drawer'), findsOneWidget);
      var money = await pos.db.moneySummary(day);
      expect(money.cash.expected, const Money.pesos(850));

      await tester.tap(find.byTooltip('Remove Paper cups'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      money = await pos.db.moneySummary(day);
      expect(money.cash.expected, const Money.pesos(1000));
      final log = (await pos.db.auditLogOn(day)).single;
      expect(log.action, AuditAction.expenseRemoved);
      expect(log.amount, const Money.pesos(150));
    },
  );

  testWidgets('reports show the day and save as a spreadsheet', (tester) async {
    final pos = TestPos();
    await pos.pump(tester, const Size(1440, 900));
    await addCarbonara(tester, times: 2);
    await tester.tap(find.text('Pay  ·  ₱440.00'));
    await tester.pumpAndSettle();
    await payWith(tester, 'Cash');
    await tester.tap(find.text('Next order'));
    await tester.pumpAndSettle();

    await openMenu(tester, 'Reports');
    await tester.pumpAndSettle();
    expect(find.text('₱440.00'), findsWidgets);
    expect(find.text('1.  Italian Carbonara'), findsOneWidget);
    expect(find.text('2 sold'), findsOneWidget);
    expect(find.text('Busiest hours'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Totals (spreadsheet)'));
    await tester.pumpAndSettle();
    final csv = utf8.decode(
      pos.files.saved['cafe-nahum-sales-2026-12-11-to-2026-12-11.csv']!,
    );
    expect(csv, contains('Sales,440.00'));
    expect(csv, contains('Italian Carbonara,2,440.00'));
    expect(csv, contains('Mara,1,440.00'));

    await tester.tap(find.text('Yesterday'));
    await tester.pumpAndSettle();
    expect(find.text('No sales or expenses in these days.'), findsOneWidget);
  });

  group('backups', () {
    testWidgets('back up, keep selling, then restore exactly what was saved', (
      tester,
    ) async {
      final pos = TestPos();
      final folder = await tester.runAsync(
        () => Directory.systemTemp.createTemp('nahum-auto'),
      );
      addTearDown(() => folder!.delete(recursive: true));
      pos.backupFolder = folder;
      await pos.pump(tester, const Size(1440, 900));

      // One sale with a receipt photo.
      await addCarbonara(tester);
      await tester.tap(find.text('Pay  ·  ₱220.00'));
      await tester.pumpAndSettle();
      await payWith(tester, 'Cash');
      await tester.tap(find.text('Next order'));
      await tester.pumpAndSettle();
      pos.photos.files['p-1.jpg'] = Uint8List.fromList([7, 7, 7]);
      final saved = await pos.db.ordersOn(day);

      await openMenu(tester, 'Backups');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Back up now'));
      await settleFiles(tester);
      final backup = pos.files.saved['cafe-nahum-backup-2026-12-11.zip']!;
      expect(
        find.text('Backup saved as cafe-nahum-backup-2026-12-11.zip.'),
        findsOneWidget,
      );

      // Life goes on: another sale, a lost photo.
      await pos.db.saveOrder(
        Order(
          id: 'later',
          number: 2,
          createdAt: pos.now,
          lines: saved.single.lines,
        ),
      );
      pos.photos.files.clear();

      // A file that is not a backup changes nothing.
      pos.files.next = (name: 'notes.zip', bytes: Uint8List.fromList([1, 2]));
      await tester.tap(find.text('Restore from a file'));
      await settleFiles(tester);
      expect(
        find.text('This file is not a Café Nahum backup.'),
        findsOneWidget,
      );
      expect(await pos.db.orderCount(), 2);

      pos.files.next = (name: 'backup.zip', bytes: backup);
      await tester.tap(find.text('Restore from a file'));
      await settleFiles(tester);
      expect(
        find.textContaining('1 orders and 1 receipt photos'),
        findsOneWidget,
      );
      await tester.tap(find.text('Replace and restore'));
      await settleFiles(tester);

      // Back to signing in, with the backup's data.
      expect(find.text('Hi, Mara!'), findsOneWidget);
      final restored = await pos.db.ordersOn(day);
      expect(restored.map((o) => o.id), saved.map((o) => o.id));
      expect(restored.single.total, const Money.pesos(220));
      expect(pos.photos.files.keys, ['p-1.jpg']);
      final log = await pos.db.auditLogOn(day);
      expect(log.first.action, AuditAction.dataRestored);

      // What was here before is kept with the automatic backups.
      final kept = await tester.runAsync(() => folder!.list().toList());
      expect(kept!.single.path, endsWith('before-restore.zip'));

      await typePin(tester, 'PIN', TestPos.pin);
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Pasta'), findsWidgets);
    });
  });

  testWidgets('first run: café details, VAT, QR codes and the menu', (
    tester,
  ) async {
    final pos = TestPos(signedIn: null, openDay: false, setupDone: false);
    await pos.pump(tester, const Size(1440, 900));
    await tester.enterText(find.widgetWithText(TextField, 'Your name'), 'Mara');
    await typePin(tester, 'PIN (4 to 6 digits)', '2580');
    await typePin(tester, 'PIN again', '2580');
    await tester.tap(find.text('Start using Café Nahum'));
    await tester.pumpAndSettle();

    expect(find.text('Setting up  ·  step 1 of 5'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Café name'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'TIN (optional)'),
      '123-456-789-00000',
    );
    await tester.tap(find.text('Non-VAT'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save and continue'));
    await tester.pumpAndSettle();

    // The recovery code only counts once it has been written down.
    final code = tester
        .widget<SelectableText>(find.byKey(const ValueKey('recovery-code')))
        .data!;
    final last4 = find.widgetWithText(
      TextField,
      'Last 4 characters, from your paper',
    );
    await tester.enterText(last4, '----');
    await tester.pumpAndSettle();
    await tester.tap(find.text('I wrote it down'));
    await tester.pumpAndSettle();
    expect(pos.protection.hasCode, isFalse);
    await tester.enterText(last4, code.split('-').last.toLowerCase());
    await tester.pumpAndSettle();
    await tester.tap(find.text('I wrote it down'));
    await tester.pumpAndSettle();
    expect(await pos.protection.isCode(code), isTrue);

    expect(find.text('Payment QR codes'), findsWidgets);
    pos.files.next = (name: 'gcash.png', bytes: png);
    await tester.tap(find.text('Add GCash QR'));
    await tester.pumpAndSettle();
    expect(find.text('Added'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Staff'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.textContaining('items in 12 categories'), findsOneWidget);
    await tester.tap(find.text('Start selling'));
    await tester.pumpAndSettle();

    final s = await pos.db.cafeSettings();
    expect(s.setupDone, isTrue);
    expect(s.vatStatus, VatStatus.nonVat);
    expect(s.tin, '123-456-789-00000');
    expect((await pos.db.paymentQrCodes()).keys, ['gcash']);

    // Then on to the usual start of a day, and selling as non-VAT.
    await tester.enterText(
      find.widgetWithText(TextField, 'Starting cash'),
      '500',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open the day'));
    await tester.pumpAndSettle();
    // The short tour, the first time.
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await addCarbonara(tester);
    await tester.tap(find.text('Pay  ·  ₱220.00'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'GCash'));
    await tester.pumpAndSettle();
    expect(find.text('Show the GCash QR code'), findsOneWidget);
    await tester.tap(find.text('Complete sale'));
    await tester.pumpAndSettle();
    final order = (await pos.db.ordersOn(day)).single;
    expect(order.vatStatus, VatStatus.nonVat);
    expect(order.bill.vatAmount, Money.zero);
  });
}
