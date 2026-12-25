import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_pos/features/help/help_topics.dart';
import 'package:nahum_pos/features/practice/practice_host.dart';
import 'package:nahum_pos/version.dart';

import 'service_data.dart';
import 'support.dart';

Future<void> _tapText(WidgetTester tester, String t) async {
  await tester.ensureVisible(find.text(t).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(t).last);
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, String entry) async {
  await tester.tap(find.byTooltip('Menu'));
  await tester.pumpAndSettle();
  await _tapText(tester, entry);
}

/// Everything in the records, to see that nothing touched them. The
/// activity log is left out: practising is written there.
Future<Map<String, List<Object?>>> _everything(PosDatabase db) async {
  final tables = await db
      .customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%' AND name <> 'audit_log'",
      )
      .get();
  return {
    for (final t in tables)
      t.read<String>('name'): [
        for (final r
            in await db
                .customSelect('SELECT * FROM "${t.read<String>('name')}"')
                .get())
          '${r.data}',
      ],
  };
}

void main() {
  test('help names only buttons that are in the app', () {
    final source = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            !f.path.contains('${Platform.pathSeparator}help'))
          f.readAsStringSync(),
    ].join();
    for (final t in helpTopics.values.expand((t) => t)) {
      for (final step in t.steps) {
        final parts = step.split('*');
        expect(parts.length.isOdd, isTrue, reason: step);
        for (var i = 1; i < parts.length; i += 2) {
          final name = parts[i];
          expect(
            source.contains("'$name'") ||
                source.contains("'$name  ·") ||
                source.contains('Text(\'$name'),
            isTrue,
            reason: '"$name" in "${t.title}" is not a button',
          );
        }
      }
    }
  });

  test('a year of days shows every tip', () {
    expect({
      for (var d = 0; d < 365; d++) tipFor(DateTime(2027, 1, 1 + d)),
    }, tips.toSet());
  });

  test('the version shown is the version built', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains(
        RegExp('^version: ${RegExp.escape(appVersion)}\\+', multiLine: true),
      ),
    );
  });

  testWidgets('help is found by typing what you want', (tester) async {
    final pos = TestPos();
    await pos.pump(tester, const Size(400, 900));
    await _open(tester, 'Help');
    await tester.enterText(find.byType(TextField), 'utang');
    await tester.pumpAndSettle();
    expect(find.text('Let someone pay later'), findsOneWidget);
    expect(find.text('Sell a drink'), findsNothing);
    await _tapText(tester, 'Let someone pay later');
    expect(find.textContaining('It waits under'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Nothing about that yet'), findsOneWidget);
  });

  testWidgets('the tour shows once to each new person', (tester) async {
    final pos = TestPos(newHere: true);
    await pos.pump(tester, const Size(400, 900));
    expect(find.text('Tap a price'), findsOneWidget);
    for (final next in [
      'Check the slip',
      'Take the money',
      'Everything else',
    ]) {
      await _tapText(tester, 'Next');
      expect(find.text(next), findsOneWidget);
    }
    await _tapText(tester, 'Start');
    await tester.pumpWidget(pos.app());
    await tester.pumpAndSettle();
    expect(find.text('Tap a price'), findsNothing);
  });

  testWidgets('practice sells, closes and leaves the records alone', (
    tester,
  ) async {
    final pos = TestPos();
    await fillService(pos);
    await pos.pump(tester, const Size(1440, 1000));
    final before = await _everything(pos.db);

    await _open(tester, 'Help');
    await _tapText(tester, 'Practise');
    expect(find.text('Practice. Nothing here is saved.'), findsOneWidget);

    await tester.tap(
      find.bySemanticsLabel(RegExp('^Add Nahum Latte, Iced 16oz')),
    );
    await tester.pumpAndSettle();
    await _tapText(tester, 'Pay  ·  ₱175.00');
    // The bar stays above a sheet, too.
    expect(
      find.text('Practice. Nothing here is saved.').hitTestable(),
      findsOne,
    );
    await _tapText(tester, 'Exact');
    await _tapText(tester, 'Complete sale');
    await _tapText(tester, 'Next order');

    // Real customers and backups are not there.
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('Backups'), findsNothing);
    await _tapText(tester, 'Customers');
    expect(find.text('Practice Regular'), findsOneWidget);
    expect(find.text('Ana Test'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _open(tester, 'Settings');
    await tester.scrollUntilVisible(
      find.textContaining('Works without the internet'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Recovery code'), findsNothing);

    // Locking still works, with a PIN anyone can read.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await _tapText(tester, 'Lock');
    expect(find.text('The practice PIN is 1234.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '1234');
    await tester.pumpAndSettle();
    await _tapText(tester, 'Sign in');

    pos.now = pos.now.add(const Duration(minutes: 9));
    await _tapText(tester, 'Stop practising');
    expect(find.text('Practice. Nothing here is saved.'), findsNothing);
    expect(await _everything(pos.db), before);
    // The owner can see it happened, and that one order was made there.
    final log = await pos.db.auditLogOn(DateTime(2026, 12, 11));
    expect(
      log.map((e) => e.detail),
      containsAll([
        'Started practising',
        'Stopped practising after 9 minutes, 1 practice order',
      ]),
    );
  });

  testWidgets('practice ends by itself when nobody touches it', (tester) async {
    final pos = TestPos();
    await pos.pump(tester, const Size(400, 900));
    await _open(tester, 'Help');
    await _tapText(tester, 'Practise');
    expect(find.text('Practice. Nothing here is saved.'), findsOneWidget);
    await tester.pump(practiceQuiet);
    await tester.pumpAndSettle();
    expect(find.text('Practice. Nothing here is saved.'), findsNothing);
  });

  testWidgets('an order being built waits while someone practises', (
    tester,
  ) async {
    final pos = TestPos();
    await pos.pump(tester, const Size(1440, 900));
    await tester.tap(
      find.bySemanticsLabel(RegExp('^Add Nahum Latte, Iced 16oz')),
    );
    await tester.pumpAndSettle();
    await _open(tester, 'Help');
    await _tapText(tester, 'Practise');
    expect(find.text('Pay  ·  ₱175.00'), findsNothing);
    await _tapText(tester, 'Stop practising');
    await tester.pumpAndSettle();
    expect(find.text('Pay  ·  ₱175.00'), findsOneWidget);
  });
}
