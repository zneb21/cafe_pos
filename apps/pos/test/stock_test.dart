import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import 'stock_data.dart';
import 'support.dart';

final _day = DateTime(2026, 12, 11);

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, String entry) async {
  await tester.tap(find.byTooltip('Menu'));
  await tester.pumpAndSettle();
  await _tap(
    tester,
    find.descendant(
      of: find.byType(MenuItemButton),
      matching: find.textContaining(entry),
    ),
  );
}

Future<void> _pick(WidgetTester tester, String field, String name) async {
  await tester.enterText(find.widgetWithText(TextField, field), name);
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(MenuItemButton, name).last);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String field, String text) async {
  await tester.enterText(find.widgetWithText(TextField, field), text);
  await tester.pumpAndSettle();
}

Future<Ingredient> _left(TestPos pos, String id) async =>
    (await pos.db.recipeBook()).ingredients[id]!;

Future<TestPos> _pump(
  WidgetTester tester, {
  bool stock = true,
  StaffRole role = StaffRole.owner,
}) async {
  final pos = TestPos(
    signedIn: StaffMember(id: 'me', name: 'Mara', role: role),
  );
  if (stock) await fillStock(pos);
  await pos.pump(tester, const Size(1280, 1000));
  return pos;
}

void main() {
  testWidgets('from an empty shelf to a drink with a known cost', (
    tester,
  ) async {
    final pos = await _pump(tester, stock: false);
    await _open(tester, 'Stock');
    await _tap(tester, find.text('Add common café items'));
    expect(find.text('Oat milk'), findsOneWidget);

    await _tap(tester, find.text('Coffee beans'));
    await _type(tester, 'How much is in one', '1 kg');
    await _type(tester, 'Price of 1 kg', '800');
    await _tap(tester, find.text('Save'));
    expect(find.text('₱800.00 per kg'), findsOneWidget);

    await _tap(tester, find.text('Recipes and costs'));
    await _tap(tester, find.text('Nahum Latte'));
    await _tap(tester, find.text('Add an ingredient'));
    await _pick(tester, 'Ingredient', 'Coffee beans');
    await _type(tester, 'Amount', '18');
    // ₱175 less VAT is ₱156.25; 18 g at ₱800 a kilo is ₱14.40.
    expect(find.text('Costs ₱14.40, leaves ₱141.85 (91%)'), findsOneWidget);
    await _tap(tester, find.text('Save'));

    final book = await pos.db.recipeBook();
    expect(book.recipes.values.single.single.amount, 18000);
    final log = await pos.db.auditLogOn(_day);
    expect(
      log.map((e) => e.detail),
      containsAll([
        'Coffee beans: price is now ₱800.00 per kg',
        startsWith('Changed the recipe of Nahum Latte'),
      ]),
    );
  });

  testWidgets('a delivery adds stock, its price and one expense', (
    tester,
  ) async {
    final pos = await _pump(tester);
    await _open(tester, 'Stock');
    await _tap(tester, find.text('Receive a delivery'));
    await _tap(tester, find.text('Test Dairy'));
    await _pick(tester, 'Item 1', 'Fresh milk');
    await _type(tester, 'How many × 1 L carton', '6');
    expect(find.text('= 6 L'), findsOneWidget);
    await _type(tester, 'Paid for all of it', '660');
    await _tap(tester, find.text('Cash drawer'));
    await _tap(tester, find.text('Add to stock  ·  ₱660.00'));

    final milk = await _left(pos, 'milk');
    expect(milk.onHand, 7500000);
    // 1.5 L at ₱100 and 6 L at ₱110.
    expect(milk.cost, const Money.pesos(108));
    final expense = (await pos.db.expensesBetween(
      _day,
      DateTime(2026, 12, 12),
    )).single;
    expect(expense.amount, const Money.pesos(660));
    expect(expense.fromDrawer, isTrue);
    expect(expense.forStock, isTrue);
    expect(find.text('Running low'), findsNothing);
  });

  testWidgets('counting only the milk changes only the milk', (tester) async {
    final pos = await _pump(tester);
    await _open(tester, 'Stock');
    await _tap(tester, find.text('Count'));
    await _type(tester, 'Fresh milk', '1.2 L');
    await _tap(tester, find.text('Save 1 count'));
    expect(find.text('300 ml less than recorded'), findsOneWidget);
    expect(find.text('₱30.00'), findsOneWidget);
    await _tap(tester, find.text('Done'));
    expect((await _left(pos, 'milk')).onHand, 1200000);
    expect((await _left(pos, 'beans')).onHand, 2000000);
  });

  testWidgets('a barista can throw away and make batches, without prices', (
    tester,
  ) async {
    final pos = await _pump(tester, role: StaffRole.barista);
    await _open(tester, 'Stock');
    expect(find.textContaining('per kg'), findsNothing);
    expect(find.text('Receive a delivery'), findsNothing);
    expect(find.text('Recipes and costs'), findsNothing);
    await _tap(tester, find.text('Make a batch'));
    await _type(tester, 'How much came out', '2 L');
    expect(find.text('200 g of Coffee beans'), findsOneWidget);
    await _tap(tester, find.text('Add to stock'));
    expect((await _left(pos, 'brew')).onHand, 2000000);

    await _tap(tester, find.text('Throw away'));
    await _pick(tester, 'What', 'Cold brew');
    await _type(tester, 'How much', '500');
    await _tap(tester, find.text('Expired'));
    await _tap(tester, find.text('Take off stock'));
    expect((await _left(pos, 'brew')).onHand, 1500000);
    expect(
      (await pos.db.auditLogOn(_day)).first.detail,
      '500 ml of Cold brew: Expired',
    );
  });

  testWidgets('a cashier does not see stock', (tester) async {
    await _pump(tester, role: StaffRole.cashier);
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Stock'), findsNothing);
  });

  testWidgets('the shopping list copies whole packs by supplier', (
    tester,
  ) async {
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
    await _pump(tester);
    await _open(tester, 'Stock');
    await _tap(tester, find.text('Shopping list'));
    await _tap(tester, find.text('Copy the list'));
    expect(copied, 'Test Dairy\n- Fresh milk: 5 × 1 L carton');
  });

  testWidgets('what ran out leaves the register only if the owner said so', (
    tester,
  ) async {
    final pos = await _pump(tester);
    Future<void> restart() async {
      await tester.pumpWidget(pos.app());
      await tester.pumpAndSettle();
    }

    // Milk only warns, so the latte keeps selling.
    await pos.db.countStock({'milk': 0, 'oat': 0}, at: pos.now);
    await restart();
    await _tap(tester, find.text('Nahum Latte'));
    final oat = find.widgetWithText(FilterChip, 'Oat milk  +₱50');
    expect(tester.widget<FilterChip>(oat).onSelected, isNull);
    Navigator.of(tester.element(oat)).pop();
    await tester.pumpAndSettle();

    final beans = await _left(pos, 'beans');
    await pos.db.saveIngredient(
      Ingredient(
        id: beans.id,
        name: beans.name,
        unit: beans.unit,
        cost: beans.cost,
        autoSoldOut: true,
      ),
      at: pos.now,
    );
    await pos.db.countStock({'beans': 0}, at: pos.now);
    await restart();
    final out = find.bySemanticsLabel(
      RegExp('^Sold out: Nahum Latte, Iced 16'),
    );
    expect(out, findsOneWidget);
    await tester.tap(out, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Add items to start'), findsOneWidget);
    // Other sizes, with no recipe, still sell.
    await tester.tap(find.bySemanticsLabel(RegExp('^Add Nahum Latte, Hot')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Pay  ·'), findsOneWidget);
  });

  for (final made in [false, true]) {
    testWidgets('voiding an order that was ${made ? '' : 'not '}made', (
      tester,
    ) async {
      final pos = await _pump(tester);
      await tester.tap(
        find.bySemanticsLabel(RegExp('^Add Nahum Latte, Iced 16')),
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.textContaining('Pay  ·'));
      await _tap(tester, find.text('Complete sale'));
      await _tap(tester, find.text('Next order'));
      expect((await _left(pos, 'beans')).onHand, 1982000);

      await _open(tester, 'Orders');
      await _tap(tester, find.textContaining('Order #1'));
      await _tap(tester, find.text('Void order'));
      await _tap(tester, find.text('Made by mistake'));
      if (made) await _tap(tester, find.text('It was already made'));
      await _tap(tester, find.widgetWithText(FilledButton, 'Void order'));

      expect((await _left(pos, 'beans')).onHand, made ? 1982000 : 2000000);
      final r = await pos.db.report(_day, _day);
      expect(r.costOfGoods, Money.zero);
      expect(r.wasted, made ? const Money(3940) : Money.zero);
    });
  }

  testWidgets('reports show the profit, and where stock went', (tester) async {
    await _pump(tester);
    await tester.tap(
      find.bySemanticsLabel(RegExp('^Add Nahum Latte, Iced 16')),
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.textContaining('Pay  ·'));
    await _tap(tester, find.text('Complete sale'));
    await _tap(tester, find.text('Next order'));

    await _open(tester, 'Reports');
    expect(find.text('Profit, estimated'), findsOneWidget);
    expect(find.text('− ₱39.40'), findsOneWidget);
    expect(find.text('₱116.85'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _open(tester, 'Stock');
    await _tap(tester, find.byTooltip('More'));
    await _tap(tester, find.text('Where it went'));
    expect(find.text('Orders, by recipe 18 g'), findsOneWidget);
    expect(find.text('End 1.982 kg'), findsOneWidget);
  });
}
