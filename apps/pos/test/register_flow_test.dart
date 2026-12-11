import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_pos/app.dart';

Future<void> pumpRegister(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(child: NahumPosApp(now: DateTime(2026, 12, 11, 14))),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('desktop: build a drink, pay cash, get change', (tester) async {
    await pumpRegister(tester, const Size(1440, 900));

    expect(find.text('Nahum House Blends'), findsWidgets);
    expect(find.text('Add items to start'), findsOneWidget);

    // A drink with sizes opens the builder with the first size chosen.
    await tester.tap(find.text('Nahum Latte'));
    await tester.pumpAndSettle();
    expect(find.text('Add  ·  ₱175.00'), findsOneWidget);

    // Extras stay folded until asked for.
    expect(find.text('Oat milk  +₱50.00'), findsNothing);
    await tester.tap(find.text('Customize (milk, add-ons, extra shot)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oat milk  +₱50.00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add  ·  ₱225.00'));
    await tester.pumpAndSettle();

    expect(find.text('Pay  ·  ₱225.00'), findsOneWidget);
    expect(find.text('Iced 16oz · Oat milk'), findsOneWidget);

    await tester.tap(find.text('Pay  ·  ₱225.00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('₱500.00'));
    await tester.pumpAndSettle();
    expect(find.text('₱275.00'), findsOneWidget);
    await tester.tap(find.text('Complete sale'));
    await tester.pumpAndSettle();

    expect(find.text('Order #1 paid'), findsOneWidget);
    await tester.tap(find.text('Next order'));
    await tester.pumpAndSettle();
    expect(find.text('Order #2'), findsOneWidget);
    expect(find.text('Add items to start'), findsOneWidget);
  });

  testWidgets('food with one price is added in one tap', (tester) async {
    await pumpRegister(tester, const Size(1440, 900));
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italian Carbonara'));
    await tester.pumpAndSettle();
    expect(find.text('Pay  ·  ₱220.00'), findsOneWidget);
  });

  testWidgets('removing a line can be undone', (tester) async {
    await pumpRegister(tester, const Size(1440, 900));
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italian Carbonara'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Add items to start'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Pay  ·  ₱220.00'), findsOneWidget);
  });

  testWidgets('search finds items across categories', (tester) async {
    await pumpRegister(tester, const Size(1440, 900));
    await tester.enterText(find.byType(SearchBar), 'carbo');
    await tester.pumpAndSettle();
    expect(find.text('Italian Carbonara'), findsOneWidget);
  });

  testWidgets('coming soon items cannot be added', (tester) async {
    await pumpRegister(tester, const Size(1440, 900));
    await tester.tap(find.text('Snacks'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nahum Junior Burger'));
    await tester.pumpAndSettle();
    expect(find.text('Add items to start'), findsOneWidget);
  });

  testWidgets('phone: the order opens from a bottom bar', (tester) async {
    await pumpRegister(tester, const Size(400, 860));
    await tester.enterText(find.byType(SearchBar), 'carbonara');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italian Carbonara'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View order (1)  ·  ₱220.00'));
    await tester.pumpAndSettle();
    expect(find.text('Pay  ·  ₱220.00'), findsOneWidget);
  });

  testWidgets('tablet layout shows the menu and the order side by side', (
    tester,
  ) async {
    await pumpRegister(tester, const Size(1024, 768));
    expect(find.text('Order #1'), findsOneWidget);
    expect(find.text('Nahum Latte'), findsOneWidget);
  });

  test('Night Shift turns on from 10 PM to 5 AM', () {
    expect(themeModeFor(DateTime(2026, 12, 11, 21, 59)), ThemeMode.light);
    expect(themeModeFor(DateTime(2026, 12, 11, 22)), ThemeMode.dark);
    expect(themeModeFor(DateTime(2026, 12, 12, 4, 59)), ThemeMode.dark);
    expect(themeModeFor(DateTime(2026, 12, 12, 5)), ThemeMode.light);
  });
}
