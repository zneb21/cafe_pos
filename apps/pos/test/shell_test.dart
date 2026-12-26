import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_pos/features/history/history_screen.dart';
import 'package:nahum_pos/features/queue/queue_dock.dart';
import 'package:nahum_pos/features/queue/queue_screen.dart';
import 'package:nahum_pos/features/register/widgets/menu_browser.dart';
import 'package:nahum_pos/features/reports/reports_screen.dart';
import 'package:nahum_pos/features/shell/more_screen.dart';
import 'package:nahum_pos/features/stock/stock_screen.dart';

import 'register_flow_test.dart' show openMenu, pumpRegister;

const _ipad = Size(1180, 820);

Future<void> _tap(WidgetTester tester, Finder what) async {
  await tester.tap(what);
  await tester.pumpAndSettle();
}

Finder _price(String what) => find.bySemanticsLabel(RegExp('^Add $what'));

void main() {
  testWidgets('the bar stays, and goes straight from place to place', (
    tester,
  ) async {
    await pumpRegister(tester, _ipad);
    await _tap(tester, _price('Nahum Latte, Iced 16oz'));
    await _tap(tester, find.text('Queue'));
    expect(find.byType(QueueScreen), findsOneWidget);
    await _tap(tester, find.text('Orders'));
    expect(find.byType(HistoryScreen), findsOneWidget);
    expect(find.byType(QueueScreen), findsNothing);

    // Two taps from Stock to Reports, with nothing to go back through.
    await openMenu(tester, 'Stock');
    await tester.pumpAndSettle();
    expect(find.byType(StockScreen), findsOneWidget);
    await openMenu(tester, 'Reports');
    await tester.pumpAndSettle();
    expect(find.byType(ReportsScreen), findsOneWidget);

    // The order in progress is where it was left.
    await _tap(tester, find.text('Sell'));
    expect(find.text('Pay  ·  ₱175.00'), findsOneWidget);
  });

  testWidgets('the device back button closes one screen, not the app', (
    tester,
  ) async {
    await pumpRegister(tester, _ipad);
    await openMenu(tester, 'Reports');
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MoreScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Add items to start'), findsOneWidget);
  });

  testWidgets('locking hides the bar and closes what was open', (tester) async {
    await pumpRegister(tester, _ipad);
    await openMenu(tester, 'Reports');
    await tester.pumpAndSettle();
    await _tap(tester, find.byTooltip('Lock the register'));
    expect(find.text('Enter the password'), findsOneWidget);
    expect(find.text('Queue'), findsNothing);
    expect(find.byType(ReportsScreen), findsNothing);
  });

  testWidgets('categories keep their place beside the queue', (tester) async {
    // An iPad on its side, and the smaller 10.2-inch one.
    for (final size in [_ipad, const Size(1080, 810)]) {
      await pumpRegister(tester, size);
      await _tap(tester, find.byTooltip('Show the queue here'));
      expect(find.byType(QueueDock), findsOneWidget);
      expect(find.byType(CategoryRail), findsOneWidget);
      await _tap(tester, find.text('Pasta'));
      expect(find.text('Italian Carbonara'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Enter does nothing to the register under a sheet', (
    tester,
  ) async {
    await pumpRegister(tester, _ipad);
    await _tap(tester, _price('Nahum Latte, Iced 16oz'));
    await _tap(tester, find.text('Discount'));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Amount due'), findsNothing);
    expect(find.text('Apply discount'), findsOneWidget);
  });

  testWidgets('typing that is not saved is never lost to a stray tap', (
    tester,
  ) async {
    await pumpRegister(tester, _ipad);
    await openMenu(tester, 'Menu & prices');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Nahum Latte'));

    // Nothing typed: no question.
    await _tap(tester, find.text('Queue'));
    expect(find.byType(QueueScreen), findsOneWidget);

    await openMenu(tester, 'Menu & prices');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Nahum Latte'));
    final price = find.widgetWithText(TextField, 'Price 1');
    await _tap(tester, price);
    await tester.enterText(price, '180');
    await tester.pumpAndSettle();
    for (final way in [find.text('Queue'), find.byType(BackButton)]) {
      await _tap(tester, way);
      await _tap(tester, find.text('Stay here'));
      expect(find.text('180'), findsOneWidget);
    }
    await _tap(tester, find.text('Queue'));
    await _tap(tester, find.text('Leave'));
    expect(find.byType(QueueScreen), findsOneWidget);
  });

  testWidgets('a phone has the bar along the bottom', (tester) async {
    await pumpRegister(tester, const Size(390, 844));
    await _tap(tester, find.text('Queue'));
    expect(find.byType(QueueScreen), findsOneWidget);
    await openMenu(tester, 'Tables');
    await tester.pumpAndSettle();
    expect(find.text('No tables yet'), findsOneWidget);
    await _tap(tester, find.text('Sell'));
    expect(find.text('Search the menu'), findsOneWidget);
  });

  testWidgets('a new version waits for the order, then is one tap', (
    tester,
  ) async {
    final pos = await pumpRegister(tester, _ipad);
    final note = find.text('A new version is ready.');
    await _tap(tester, _price('Nahum Latte, Iced 16oz'));
    pos.newVersion.value = true;
    await tester.pumpAndSettle();
    expect(note, findsNothing);
    await _tap(tester, find.text('Clear'));
    expect(note, findsOneWidget);
    await _tap(tester, find.text('Update now'));
    expect(pos.updated, 1);
  });

  testWidgets('a new version can be left for later', (tester) async {
    final pos = await pumpRegister(tester, const Size(390, 844));
    pos.newVersion.value = true;
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Later'));
    expect(find.text('A new version is ready.'), findsNothing);
    expect(pos.updated, 0);
  });
}
