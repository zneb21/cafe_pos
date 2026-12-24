import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

const _size = Variant(id: 'i16', name: 'Iced 16oz', price: Money.pesos(175));
const _latte = MenuItem(
  id: 'latte',
  name: 'Latte',
  categoryId: 'coffee',
  variants: [_size],
);
const _oat = Modifier(id: 'oat', name: 'Oat milk', price: Money.pesos(50));

DateTime _at(int day, [int hour = 14]) => DateTime(2026, 12, day, hour);
DateTime _d(int day) => DateTime(2026, 12, day);

OrderLine _line(int n, [List<Modifier> mods = const []]) =>
    OrderLine(item: _latte, variant: _size, quantity: n, modifiers: mods);

var _number = 0;
Order _order(String id, int day, List<OrderLine> lines) =>
    Order(id: id, number: ++_number, createdAt: _at(day), lines: lines);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late PosDatabase db;

  Ingredient ing(String id, StockUnit unit, int onHand, int pesos) =>
      Ingredient(
        id: id,
        name: id,
        unit: unit,
        onHand: onHand,
        cost: Money.pesos(pesos),
      );

  setUp(() async {
    db = PosDatabase(NativeDatabase.memory());
    // Sunday evening: 2 kg of beans at ₱800, 5 L of milk at ₱100, 2 L of
    // oat milk at ₱200, 100 cups at ₱5.
    for (final i in [
      ing('beans', StockUnit.gram, 2000000, 800),
      ing('milk', StockUnit.milliliter, 5000000, 100),
      ing('oat', StockUnit.milliliter, 2000000, 200),
      ing('cup', StockUnit.piece, 100000, 5000),
    ]) {
      await db.saveIngredient(i, at: _at(6));
    }
    await db.saveRecipe('latte', 'i16', const [
      RecipePart('beans', 18000),
      RecipePart('milk', 200000),
      RecipePart('cup', 1000),
    ]);
    await db.saveAddOn('oat', const [SwapsPart(from: 'milk', to: 'oat')]);
  });
  tearDown(() => db.close());

  Future<int> left(String id) async =>
      (await db.recipeBook()).ingredients[id]!.onHand;

  /// Stock on hand must always be the sum of what moved.
  Future<void> addsUp() async {
    final use = await db.stockUse(_d(1), _d(31));
    for (final i in (await db.recipeBook()).ingredients.values) {
      expect(use[i.id]?.closing ?? 0, i.onHand, reason: i.id);
    }
  }

  test('a week matches the sums done by hand', () async {
    // Monday: 2 plain, 1 with oat milk.
    await db.saveOrder(
      _order('mon', 7, [
        _line(2),
        _line(1, [_oat]),
      ]),
    );
    // Tuesday: a kilo of beans for ₱1,000. 1,946 g were left at ₱800, so
    // the average is ₱2,556.80 / 2.946 kg = ₱867.89. Then 10 plain.
    await db.receiveDelivery(
      id: 'd1',
      at: _at(8, 9),
      supplierName: 'Roaster',
      lines: [
        DeliveryLine(
          ingredientId: 'beans',
          amount: 1000000,
          paid: const Money.pesos(1000),
        ),
      ],
      expense: Expense(
        id: 'e1',
        at: _at(8, 9),
        category: ExpenseCategory.ingredients,
        description: 'Roaster',
        amount: const Money.pesos(1000),
        fromDrawer: false,
      ),
    );
    expect(
      (await db.recipeBook()).ingredients['beans']!.cost,
      const Money(86789),
    );
    await db.saveOrder(_order('tue', 8, [_line(10)]));
    // Wednesday: half a litre of milk spilled.
    expect(
      await db.wasteStock('milk', 500000, at: _at(9), reason: 'Spilled'),
      const Money.pesos(50),
    );
    // Thursday: 2 voided before making, 1 voided after.
    final a = _order('thu1', 10, [_line(2)]);
    final b = _order('thu2', 10, [_line(1)]);
    await db.saveOrder(a);
    await db.saveOrder(b);
    await db.saveOrder(a.voided('Changed mind'), at: _at(10, 15));
    await db.saveOrder(b.voided('Wrong'), wasMade: true, at: _at(10, 15));
    // Friday: 150 ml of milk is missing, the beans are right.
    expect(
      await db.countStock({'milk': 1750000, 'beans': 2748000}, at: _at(11)),
      {'milk': -150000},
    );

    final use = await db.stockUse(_d(7), _d(13));
    final beans = use['beans']!;
    expect(beans.opening, 2000000);
    expect(beans.of(StockMovementKind.delivery), 1000000);
    expect(beans.expected, 234000);
    expect(beans.wasted, 18000);
    expect(beans.missing, 0);
    expect(beans.closing, 2748000);
    final milk = use['milk']!;
    expect(milk.opening, 5000000);
    expect(milk.expected, 2400000);
    expect(milk.wasted, 700000);
    expect(milk.missing, 150000);
    expect(milk.missingValue, const Money.pesos(15));
    expect(milk.actual, 2550000);
    expect(milk.closing, 1750000);
    expect(use['oat']!.closing, 1800000);
    expect(use['cup']!.closing, 86000);
    await addsUp();

    final r = await db.report(_d(7), _d(13));
    // Monday ₱138.20: two at ₱39.40 and one at ₱59.40. Tuesday ₱406.22:
    // ₱156.22 beans, ₱200 milk, ₱50 cups.
    expect(r.costOfGoods, const Money(13820 + 40622));
    expect(r.wasted, const Money(5000 + 4062));
    expect(r.sales, const Money.pesos(2325));
    expect(r.vatAmount, const Money(6161 + 18750));
    expect(r.stockBought, const Money.pesos(1000));
    expect(r.salesWithoutCost, Money.zero);
    expect(r.estimatedProfit, const Money(144085));

    // The same from the saved records, the slow and careful way.
    final slow = SalesReport.compute(
      start: r.start,
      end: r.end,
      orders: [for (var d = 7; d <= 13; d++) ...await db.ordersOn(_d(d))],
      expenses: await db.expensesBetween(r.start, r.end),
      stock: [
        for (final id in ['beans', 'milk', 'oat', 'cup'])
          ...await db.stockHistory(id),
      ],
    );
    expect(slow.costOfGoods, r.costOfGoods);
    expect(slow.wasted, r.wasted);
    expect(slow.estimatedProfit, r.estimatedProfit);
    final (fast, careful) = (r.items['latte']!, slow.items['latte']!);
    expect(fast.costedQuantity, 13);
    expect(fast.costedSales, careful.costedSales);
    expect(fast.cost, careful.cost);
  });

  test('saving an order again uses nothing more', () async {
    final o = _order('o', 7, [
      _line(1),
    ]).savePayLater(PayLater.tab, customerName: 'Ana');
    await db.saveOrder(o);
    // A new price and recipe must not touch what was already sold.
    await db.receiveDelivery(
      id: 'd',
      at: _at(7, 15),
      lines: [
        DeliveryLine(
          ingredientId: 'milk',
          amount: 5000000,
          paid: const Money.pesos(5000),
        ),
      ],
      expense: null,
    );
    await db.saveRecipe('latte', 'i16', const [RecipePart('milk', 300000)]);
    final milk = await left('milk');
    final saved = (await db.order('o'))!;
    await db.saveOrder(
      saved.pay(
        paymentId: 'p',
        method: PaymentMethod.cash,
        tendered: saved.total,
        at: _at(8),
      ),
    );
    expect(await left('milk'), milk);
    expect((await db.order('o'))!.lines.single.cost, const Money(3940));
    await addsUp();
  });

  test(
    'adding to and taking off a saved order moves only the change',
    () async {
      final o = _order('o', 7, [_line(2)]);
      await db.saveOrder(o);
      Order withLines(List<OrderLine> lines) => Order(
        id: o.id,
        number: o.number,
        createdAt: o.createdAt,
        lines: lines,
      );
      await db.saveOrder(
        withLines([
          _line(3),
          _line(1, [_oat]),
        ]),
      );
      expect(await left('beans'), 2000000 - 4 * 18000);
      expect(await left('milk'), 5000000 - 3 * 200000);
      expect((await db.order('o'))!.lines.map((l) => l.cost), const [
        Money(3 * 3940),
        Money(5940),
      ]);
      await db.saveOrder(withLines([_line(1)]));
      expect(await left('beans'), 2000000 - 18000);
      expect(await left('oat'), 2000000);
      expect((await db.order('o'))!.lines.single.cost, const Money(3940));
      // Voiding gives back only what is still on it, and only once.
      final v = withLines([_line(1)]).voided('Oops');
      await db.saveOrder(v);
      await db.saveOrder(v);
      expect(await left('beans'), 2000000);
      await addsUp();
      expect((await db.report(_d(7), _d(7))).costOfGoods, Money.zero);
    },
  );

  test('a sale goes through with no recipe, no price or no stock', () async {
    const cake = MenuItem(
      id: 'cake',
      name: 'Cake',
      categoryId: 'c',
      variants: [_size],
    );
    await db.countStock({'milk': 0}, at: _at(7, 8));
    await db.saveOrder(
      _order('o', 7, [_line(1), OrderLine(item: cake, variant: _size)]),
    );
    expect(await left('milk'), -200000);
    final r = await db.report(_d(7), _d(7));
    expect(r.salesWithoutCost, const Money.pesos(175));
    expect(r.items['cake']!.costedQuantity, 0);
    await addsUp();
  });

  test('a batch turns ingredients into something new at their cost', () async {
    await db.saveIngredient(
      const Ingredient(
        id: 'brew',
        name: 'Cold brew',
        unit: StockUnit.milliliter,
        batch: BatchRecipe(
          makes: 1000000,
          parts: [RecipePart('beans', 100000)],
        ),
      ),
      at: _at(7),
    );
    await db.makeBatch('brew', 2000000, at: _at(7));
    final book = await db.recipeBook();
    expect(book.ingredients['beans']!.onHand, 1800000);
    expect(book.ingredients['brew']!.onHand, 2000000);
    // 200 g at ₱800 a kilo is ₱160 for 2 litres.
    expect(book.ingredients['brew']!.cost, const Money.pesos(80));
    await addsUp();
    await expectLater(db.makeBatch('milk', 1000, at: _at(7)), throwsStateError);
    await expectLater(
      db.saveIngredient(
        const Ingredient(
          id: 'brew',
          name: 'Cold brew',
          unit: StockUnit.milliliter,
          batch: BatchRecipe(makes: 1000, parts: [RecipePart('brew', 1)]),
        ),
        at: _at(7),
      ),
      throwsArgumentError,
    );
  });

  test('a delivery that fails leaves nothing behind', () async {
    await expectLater(
      db.receiveDelivery(
        id: 'd',
        at: _at(7),
        lines: [
          for (final id in ['milk', 'nope'])
            DeliveryLine(ingredientId: id, amount: 1, paid: Money.zero),
        ],
        expense: Expense(
          id: 'e',
          at: _at(7),
          category: ExpenseCategory.ingredients,
          description: 'x',
          amount: const Money.pesos(1),
          fromDrawer: true,
        ),
      ),
      throwsArgumentError,
    );
    expect(await left('milk'), 5000000);
    expect(await db.expensesBetween(_d(1), _d(31)), isEmpty);
  });

  test('ingredients in use stay; recipes follow the menu', () async {
    await expectLater(db.removeIngredient('milk'), throwsStateError);
    MenuCatalog menu(List<MenuItem> items) => MenuCatalog(
      categories: [
        MenuCategory(
          id: 'coffee',
          name: 'Coffee',
          station: Station.bar,
          items: items,
        ),
      ],
      modifierGroups: const {},
    );
    await db.keepRecipesOf(menu(const [_latte]));
    expect((await db.recipeBook()).hasRecipe('latte', 'i16'), isTrue);
    expect((await db.recipeBook()).addOns, isEmpty);
    await db.keepRecipesOf(menu(const []));
    expect((await db.recipeBook()).recipes, isEmpty);
    await db.removeIngredient('milk');
    expect((await db.recipeBook()).ingredients.keys, isNot(contains('milk')));
    expect((await db.stockHistory('milk')), hasLength(1));
  });

  test('prices are remembered by delivery and supplier', () async {
    await db.saveSupplier(const Supplier(id: 's', name: 'Dairy'));
    for (final (i, pesos) in [100, 120].indexed) {
      await db.receiveDelivery(
        id: 'd$i',
        at: _at(8 + i),
        supplierName: 'Dairy',
        lines: [
          DeliveryLine(
            ingredientId: 'milk',
            amount: 1000000,
            paid: Money.pesos(pesos),
          ),
        ],
        expense: null,
      );
    }
    await db.removeSupplier('s');
    final prices = await db.priceHistory('milk');
    expect(prices.map((p) => p.cost), const [
      Money.pesos(120),
      Money.pesos(100),
    ]);
    expect(prices.first.supplier, 'Dairy');
  });

  test('a restored backup brings stock back exactly', () async {
    await db.saveOrder(_order('o', 7, [_line(2)]));
    final copy = PosDatabase(NativeDatabase.memory());
    addTearDown(copy.close);
    await copy.replaceWith(db);
    final (a, b) = (await db.recipeBook(), await copy.recipeBook());
    expect(
      {for (final i in b.ingredients.values) i.id: (i.onHand, i.cost)},
      {for (final i in a.ingredients.values) i.id: (i.onHand, i.cost)},
    );
    expect(b.recipes.length, a.recipes.length);
    expect(b.addOns.length, a.addOns.length);
    expect((await copy.stockUse(_d(1), _d(31)))['beans']!.closing, 1964000);
    // And selling goes on from there.
    await copy.saveOrder(_order('o2', 8, [_line(1)]));
    expect((await copy.recipeBook()).ingredients['beans']!.onHand, 1946000);
  });
}
