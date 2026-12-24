import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_pos/app.dart';

import 'support.dart';

Future<void> openMenu(WidgetTester tester, String item) async {
  await tester.tap(find.byTooltip('Menu'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(item));
}

Future<TestPos> pumpRegister(WidgetTester tester, Size size) async {
  final pos = TestPos();
  await pos.pump(tester, size);
  return pos;
}

void main() {
  testWidgets('desktop: build a drink, pay cash, get change', (tester) async {
    final pos = await pumpRegister(tester, const Size(1440, 900));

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

    // The sale is on the device, with the change worked out.
    final saved = await pos.db.ordersOn(DateTime(2026, 12, 11));
    expect(saved.single.number, 1);
    expect(saved.single.status, OrderStatus.paid);
    final payment = saved.single.payments.single;
    expect(payment.method.id, 'cash');
    expect(payment.tendered, const Money.pesos(500));
    expect(payment.change, const Money.pesos(275));
  });

  testWidgets('GCash needs no reference, and the receipt photo is kept', (
    tester,
  ) async {
    final pos = await pumpRegister(tester, const Size(1440, 900));
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italian Carbonara'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay  ·  ₱220.00'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('GCash'));
    await tester.pumpAndSettle();
    expect(find.text('Reference number (optional)'), findsOneWidget);
    await tester.tap(find.text('Take receipt photo'));
    await tester.pumpAndSettle();
    expect(find.text('Receipt photo added'), findsOneWidget);
    await tester.tap(find.text('Complete sale'));
    await tester.pumpAndSettle();
    expect(find.text('Order #1 paid'), findsOneWidget);
    expect(find.text('Paid by GCash.'), findsOneWidget);
    await tester.tap(find.text('Next order'));
    await tester.pumpAndSettle();

    final payment = (await pos.db.ordersOn(
      DateTime(2026, 12, 11),
    )).single.payments.single;
    expect(payment.reference, isNull);
    expect(pos.photos.files, hasLength(1));

    // The gallery shows it; opening it lets the cashier mark it checked.
    await openMenu(tester, 'Payment photos');
    await tester.pumpAndSettle();
    expect(find.text('#1  ·  ₱220.00'), findsOneWidget);
    expect(find.text('GCash  ·  2:00 PM'), findsOneWidget);
    await tester.tap(find.text('#1  ·  ₱220.00'));
    await tester.pumpAndSettle();
    expect(find.text('₱220.00 by GCash'), findsOneWidget);
    await tester.tap(find.text('Found it in the GCash app'));
    await tester.pumpAndSettle();
    expect(find.text('Checked in the GCash app'), findsOneWidget);
    final checked = (await pos.db.order(payment.orderId))!.payments.single;
    expect(checked.verified, isTrue);
  });

  testWidgets('a photo can be removed before finishing', (tester) async {
    final pos = await pumpRegister(tester, const Size(1440, 900));
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italian Carbonara'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay  ·  ₱220.00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take receipt photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove photo'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Reference number (optional)'),
      '5521',
    );
    await tester.tap(find.text('Complete sale'));
    await tester.pumpAndSettle();
    expect(pos.photos.files, isEmpty);
    final payment = (await pos.db.ordersOn(
      DateTime(2026, 12, 11),
    )).single.payments.single;
    expect(payment.reference, '5521');
  });

  Future<void> addCarbonara(WidgetTester tester) async {
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italian Carbonara'));
    await tester.pumpAndSettle();
  }

  testWidgets('pay later saves the order under a name, then settle it', (
    tester,
  ) async {
    final pos = await pumpRegister(tester, const Size(1440, 900));
    expect(find.byTooltip('Unpaid orders  ·  ₱220.00'), findsNothing);
    await addCarbonara(tester);

    await tester.tap(find.text('Pay later'));
    await tester.pumpAndSettle();
    // A name is required.
    final save = find.widgetWithText(FilledButton, 'Save order');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.enterText(
      find.widgetWithText(TextField, 'Customer name'),
      '  Ana ',
    );
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(
      find.text('Order #1 saved for Ana. Find it under Unpaid.'),
      findsOneWidget,
    );
    expect(find.text('Order #2'), findsOneWidget);
    expect(find.text('Add items to start'), findsOneWidget);
    final unpaid = await pos.db.unpaidOrders();
    expect(unpaid.single.customerName, 'Ana');
    expect(unpaid.single.payLater, PayLater.tab);
    expect(unpaid.single.status, OrderStatus.unpaid);

    // The badge opens the list, grouped by customer.
    await tester.tap(find.byTooltip('Unpaid orders  ·  ₱220.00'));
    await tester.pumpAndSettle();
    expect(find.text('Ana'), findsOneWidget);
    expect(find.textContaining('Italian Carbonara'), findsOneWidget);
    expect(find.textContaining('Today'), findsOneWidget);

    await tester.tap(find.text('Pay  ·  ₱220.00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('GCash'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete sale'));
    await tester.pumpAndSettle();
    expect(find.text('Order #1 paid'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Everyone has paid'), findsOneWidget);

    expect(await pos.db.unpaidOrders(), isEmpty);
    final paid = (await pos.db.ordersOn(DateTime(2026, 12, 11))).single;
    expect(paid.status, OrderStatus.paid);
    expect(paid.payments.single.method.id, 'gcash');

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Unpaid orders  ·  ₱220.00'), findsNothing);
  });

  testWidgets('cancelling pay later keeps the order on the register', (
    tester,
  ) async {
    final pos = await pumpRegister(tester, const Size(1440, 900));
    await addCarbonara(tester);
    await tester.tap(find.text('Pay later'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Pay  ·  ₱220.00'), findsOneWidget);
    expect(await pos.db.unpaidOrders(), isEmpty);
  });

  testWidgets('phone: pay later from the order sheet', (tester) async {
    final pos = await pumpRegister(tester, const Size(400, 860));
    await tester.enterText(find.byType(SearchBar), 'carbonara');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italian Carbonara'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View order (1)  ·  ₱220.00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay later'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Customer name'),
      'Ben',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save order'));
    await tester.pumpAndSettle();
    expect((await pos.db.unpaidOrders()).single.customerName, 'Ben');
    expect(find.byTooltip('Unpaid orders  ·  ₱220.00'), findsOneWidget);
  });

  testWidgets('the gallery starts empty with a hint', (tester) async {
    await pumpRegister(tester, const Size(1440, 900));
    await openMenu(tester, 'Payment photos');
    await tester.pumpAndSettle();
    expect(find.text('No payment photos here'), findsOneWidget);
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
