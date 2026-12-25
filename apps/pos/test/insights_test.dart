import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_pos/features/register/menu_provider.dart';
import 'package:nahum_pos/features/reports/everything.dart';
import 'package:nahum_pos/features/reports/report_providers.dart';
import 'package:nahum_pos/features/reports/summary_pdf.dart';

import 'history_data.dart';
import 'service_data.dart';
import 'support.dart';

final _day = DateTime(2026, 12, 11);

Future<void> _tap(WidgetTester tester, Finder f) async {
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

Future<MenuCatalog> _menu() async => MenuCatalog.fromJson(
  jsonDecode(await bundledMenuJson()) as Map<String, Object?>,
);

Money _sum(List<List<String>> rows, String column, {bool skipVoided = false}) {
  final i = rows.first.indexOf(column);
  final v = rows.first.indexWhere((c) => c.startsWith('Voided'));
  return Money.sum([
    for (final r in rows.skip(1))
      if (!skipVoided || r[v].isEmpty)
        Money((double.parse(r[i]) * 100).round()),
  ]);
}

void main() {
  test('every exported total matches the report for the same days', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final pos = TestPos();
    addTearDown(pos.db.close);
    await fillHistory(pos.db);
    await fillService(pos);
    await pos.db.setReceiptNumber('h200', '0451', at: pos.now);
    final from = DateTime(2026, 11, 20);
    final to = DateTime(2026, 12, 10);
    final r = await pos.db.report(from, to);
    final zip = ZipDecoder().decodeBytes(
      await recordsZip(pos.db, from, to, staffNames: {'owner': 'Mara'}),
    );
    List<List<String>> file(String name) =>
        readCsv(utf8.decode(zip.findFile(name)!.content));

    expect(r.voidCount + r.orderCount, 21 * 9);
    expect(file('orders.csv'), hasLength(21 * 9 + 1));
    expect(
      [
        for (final row in file('orders.csv').skip(1))
          if (row.last.isNotEmpty) row.last,
      ],
      ['0451'],
    );
    expect(_sum(file('orders.csv'), 'Total', skipVoided: true), r.sales);
    expect(
      _sum(file('orders.csv'), 'VAT included', skipVoided: true),
      r.vatAmount,
    );
    expect(
      _sum(file('items.csv'), 'After discounts', skipVoided: true),
      r.sales,
    );
    expect(
      _sum(file('payments.csv'), 'Amount', skipVoided: true),
      Money.sum(r.byMethod.values),
    );
    expect(_sum(file('expenses.csv'), 'Amount'), r.expensesTotal);
    expect(file('days.csv'), hasLength(22));
    expect(file('held-for-later.csv'), hasLength(3));
    final names = zip.files.map((f) => utf8.decode(f.content)).join();
    // Regulars and vouchers have names; none of them leave in this file.
    for (final name in ['Ana Test', 'Dee Sample', 'Cy Sample']) {
      expect(names, isNot(contains(name)));
    }
  });

  test('insights leave out today and compare equal stretches', () {
    final c = comparisonFor(DateTime(2026, 12, 5), _day, _day)!;
    expect(c.to, DateTime(2026, 12, 10));
    expect(c.was, DateTime(2026, 11, 29));
    expect(c.until, DateTime(2026, 12, 4));
    expect(comparisonFor(_day, _day, _day), isNull);
  });

  test('the summary is a PDF with every font inside', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final pos = TestPos();
    addTearDown(pos.db.close);
    await fillHistory(pos.db);
    final from = DateTime(2026, 11, 20);
    final to = DateTime(2026, 12, 10);
    final bytes = await summaryPdf(
      await pos.db.report(from, to),
      from: from,
      to: to,
      cafe: 'Café Nahum',
      address: '18 Commission Civil St',
      printedAt: pos.now,
      cash: (await pos.db.moneySummary(to)).cash,
      counted: const Money.pesos(1000),
      note: 'Quiet',
    );
    expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(
      '/FontFile2'.allMatches(latin1.decode(bytes)).length,
      greaterThan(1),
    );
    const out = String.fromEnvironment('PDF');
    if (out.isNotEmpty) File(out).writeAsBytesSync(bytes);
  });

  testWidgets('Reports say what stands out, with a story behind it', (
    tester,
  ) async {
    final pos = TestPos();
    await fillHistory(pos.db);
    await pos.pump(tester, const Size(1440, 900));
    await _open(tester, 'Reports');
    expect(find.text('Worth knowing'), findsNothing);
    await _tapText(tester, 'This month');
    expect(find.text('Worth knowing'), findsOneWidget);
    expect(find.text('When people come'), findsOneWidget);
    expect(
      find.textContaining('Tue, Dec 1 to Thu, Dec 10, compared with'),
      findsOneWidget,
    );

    await _tapText(tester, 'Read it as a story');
    expect(find.text('Today at Nahum'), findsOneWidget);
    expect(find.text('Nothing sold yet.'), findsOneWidget);
    await tester.tap(find.byTooltip('Day before'));
    await tester.pumpAndSettle();
    expect(find.text('Thursday at Nahum'), findsOneWidget);
    final sales = (await pos.db.report(
      DateTime(2026, 12, 10),
      DateTime(2026, 12, 10),
    )).sales;
    expect(find.text(sales.format()), findsOneWidget);
    await _tapText(tester, 'Month');
    expect(find.text('December at Nahum'), findsOneWidget);
    expect(find.textContaining('The best day was'), findsOneWidget);
  });

  testWidgets('counting by bill fills the total and says what to put away', (
    tester,
  ) async {
    final pos = TestPos();
    await fillHistory(pos.db);
    await pos.pump(tester, const Size(1440, 900));
    await _open(tester, 'Close the day');
    await _tapText(tester, 'Next');
    await _tapText(tester, 'Next');
    await _tapText(tester, 'Count bills and coins');
    final fields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), '2');
    await tester.enterText(fields.at(3), '6');
    await tester.enterText(fields.at(5), '15');
    await tester.pumpAndSettle();
    expect(find.text('₱2,900.00'), findsOneWidget);
    await _tapText(tester, 'Use this count');
    await _tapText(tester, 'See the result');
    expect(find.text('Over by ₱1,900.00.'), findsOneWidget);
    expect(
      find.textContaining('Put ₱1,600.00 in the safe: 1 × ₱1,000, 6 × ₱100.'),
      findsOneWidget,
    );
    await _tap(tester, find.widgetWithText(FilledButton, 'Close the day'));
    await _tapText(tester, 'Read how the day went');
    expect(find.text('Today at Nahum'), findsOneWidget);
  });

  testWidgets('past counts add up', (tester) async {
    final pos = TestPos();
    await fillHistory(pos.db);
    await pos.pump(tester, const Size(400, 900));
    await _open(tester, 'Money');
    await _tapText(tester, 'Past counts');
    expect(find.text('The last 28 closed days'), findsOneWidget);
    expect(find.text('Short ₱50.00'), findsNWidgets(2));
    expect(find.text('in all. 27 of 28 exactly right.'), findsOneWidget);
    expect(find.textContaining('Long queue'), findsOneWidget);
  });

  testWidgets('an item gets a picture, allergens, hours and later prices', (
    tester,
  ) async {
    final pos = TestPos();
    await fillService(pos);
    await pos.pump(tester, const Size(1440, 1000));
    await _open(tester, 'Menu');
    await _tapText(tester, 'Nahum Latte');
    await _tapText(tester, 'Set new prices for later');
    await _type(tester, 'Iced 16oz, now ₱175.00', '189');
    await _tapText(tester, 'Set');
    expect(find.text('From Sat, Dec 12'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Take it off').evaluate().isEmpty
          ? find.text('Add a picture')
          : find.text('Take it off'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await _tapText(tester, 'Milk');
    await _tapText(tester, 'Peanuts');
    await _tapText(tester, 'Add a picture');
    await _tapText(tester, 'Save');
    expect(find.textContaining('New prices Sat, Dec 12'), findsOneWidget);
    expect(pos.photos.files.keys.single, startsWith('menu'));

    await tester.pageBack();
    await tester.pumpAndSettle();
    // Still today's price, and Ana is warned about.
    await _tapText(tester, 'Add name');
    await _type(tester, 'Name to call out', 'an');
    await _tapText(tester, 'Ana Test');
    await _tapText(tester, 'Nahum Latte');
    expect(find.text('Contains milk and peanuts'), findsOneWidget);
    await _tapText(tester, 'Add  ·  ₱175.00');
    expect(find.text('Nahum Latte contains peanuts'), findsOneWidget);
    await _tapText(tester, 'Biscoff Latte');
    await _tap(tester, find.textContaining('Add  ·'));
    expect(
      find.text('Allergens not listed for Biscoff Latte. Ask who makes it.'),
      findsOneWidget,
    );
    await _tapText(tester, 'Clear');

    // The new price starts when the next day is opened.
    await pos.db.closeDay(_day, counted: const Money.pesos(1000));
    pos.now = DateTime(2026, 12, 12, 14);
    await tester.pumpWidget(pos.app());
    await tester.pumpAndSettle();
    await _tapText(tester, 'Open the day');
    await _tapText(tester, 'Nahum Latte');
    expect(find.text('Add  ·  ₱189.00'), findsOneWidget);
    final log = await pos.db.auditLogOn(DateTime(2026, 12, 12));
    expect(
      log.map((e) => e.detail),
      contains('Nahum Latte, Iced 16oz: ₱175.00 to ₱189.00'),
    );
  });

  testWidgets('outside its hours an item says when, and can still be sold', (
    tester,
  ) async {
    final pos = TestPos();
    final menu = await _menu();
    final latte = menu.items.firstWhere((i) => i.name == 'Nahum Latte');
    await pos.db.saveMenuJson(
      jsonEncode(
        menu
            .withItem(
              latte.copyWith(
                served: () => const ServedHours(from: 360, to: 660),
              ),
            )
            .toJson(),
      ),
      pos.now,
    );
    await pos.pump(tester, const Size(1440, 900));
    expect(find.text('6 AM to 11 AM'), findsOneWidget);
    await tester.longPress(find.text('Nahum Latte'));
    await tester.pumpAndSettle();
    await _tapText(tester, 'Add it anyway');
    await _tapText(tester, 'Add  ·  ₱175.00');
    expect(find.text('Pay  ·  ₱175.00'), findsOneWidget);

    // It comes back by itself when its time comes.
    pos.now = DateTime(2026, 12, 12, 6);
    await pos.db.openDay(DateTime(2026, 12, 12), const Money.pesos(1000));
    await pos.db.closeDay(_day, counted: const Money.pesos(1000));
    await tester.pumpWidget(pos.app());
    await tester.pumpAndSettle();
    expect(find.text('6 AM to 11 AM'), findsNothing);
  });

  testWidgets('a menu spreadsheet is shown before it changes anything', (
    tester,
  ) async {
    final pos = TestPos();
    await pos.pump(tester, const Size(1000, 900));
    await _open(tester, 'Menu');
    pos.files.next = (
      name: 'menu.csv',
      bytes: Uint8List.fromList(
        latin1.encode(
          'Category,Item,Size,Price,Made at\n'
          'Nahum House Blends,Nahum Latte,Iced 16oz,180,\n'
          'Café Extras,Water,,25,kitchen\n'
          'Nahum House Blends,Coco Latte,Iced 16oz,soon,\n',
        ),
      ),
    );
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await _tapText(tester, 'Load a spreadsheet');
    expect(
      find.text('Nahum Latte, Iced 16oz: ₱175.00 to ₱180.00'),
      findsOneWidget,
    );
    expect(find.text('Added category Café Extras'), findsOneWidget);
    expect(find.textContaining('Row 4: Coco Latte has no price'), findsOne);
    expect(await pos.db.menuJson(), isNull);
    await _tapText(tester, 'Make 3 changes');
    final saved = MenuCatalog.fromJson(
      jsonDecode((await pos.db.menuJson())!) as Map<String, Object?>,
    );
    expect(saved.items.last.name, 'Water');
    expect(saved.items.last.station, Station.kitchen);

    pos.files.next = (name: 'x.csv', bytes: Uint8List.fromList([1, 2]));
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await _tapText(tester, 'Load a spreadsheet');
    expect(find.textContaining('The first row must name'), findsOneWidget);
  });
}
