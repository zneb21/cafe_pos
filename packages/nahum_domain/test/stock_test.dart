import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

const _g = StockUnit.gram;
const _ml = StockUnit.milliliter;
const _pc = StockUnit.piece;

const _iced = Variant(id: 'i', name: 'Iced 16oz', price: Money.pesos(175));
const _hot = Variant(id: 'h', name: 'Hot 12oz', price: Money.pesos(175));
const _latte = MenuItem(
  id: 'latte',
  name: 'Latte',
  categoryId: 'c',
  variants: [_iced, _hot],
  modifierGroupIds: ['milk'],
);
const _oatMilk = Modifier(id: 'oat', name: 'Oat milk', price: Money.pesos(50));
const _extraMilk = Modifier(id: 'splash', name: 'Splash of milk');
const _lessIce = Modifier(id: 'less-ice', name: 'Less ice');
const _syrup = Modifier(id: 'syrup', name: 'Syrup', price: Money.pesos(20));

RecipeBook _book({int oat = 1000000, bool stop = false}) => RecipeBook(
  ingredients: {
    'milk': const Ingredient(
      id: 'milk',
      name: 'Milk',
      unit: _ml,
      onHand: 1000000,
      cost: Money.pesos(100),
    ),
    'oat': Ingredient(
      id: 'oat',
      name: 'Oat',
      unit: _ml,
      onHand: oat,
      autoSoldOut: stop,
      cost: const Money.pesos(200),
    ),
    'ice': const Ingredient(id: 'ice', name: 'Ice', unit: _g),
  },
  recipes: const {
    (itemId: 'latte', variantId: 'i'): [
      RecipePart('milk', 200000),
      RecipePart('ice', 150000),
    ],
    (itemId: 'latte', variantId: 'h'): [RecipePart('milk', 250000)],
  },
  addOns: const {
    'oat': [SwapsPart(from: 'milk', to: 'oat')],
    'splash': [AddsPart('milk', 30000)],
    'less-ice': [SwapsPart(from: 'ice', to: 'ice', percent: 50)],
  },
);

OrderLine _line(Variant v, [List<Modifier> m = const [], int n = 1]) =>
    OrderLine(item: _latte, variant: v, modifiers: m, quantity: n);

void main() {
  test('amounts read and write the way people say them', () {
    expect(_g.format(18500), '18.5 g');
    expect(_g.format(1250000), '1.25 kg');
    expect(_ml.format(2000000), '2 L');
    expect(_pc.format(1000), '1 pc');
    expect(_pc.format(1500000), '1500 pcs');
    expect(_g.format(-20000), '−20 g');
    expect(_g.format(0), '0 g');

    expect(_g.parse('18.5'), 18500);
    expect(_g.parse('1.5 kg'), 1500000);
    expect(_g.parse('1,200g'), 1200000);
    expect(_ml.parse('2L'), 2000000);
    expect(_pc.parse('12 pcs'), 12000);
    expect(_pc.parse('0.5'), 500);
    for (final bad in ['', '.', 'x', '-5', '2 L', '1.2.3', '9999999999']) {
      expect(_g.parse(bad), isNull, reason: bad);
    }
  });

  test('add-ons swap first, then add, for the whole quantity', () {
    final b = _book();
    expect(b.usage(_line(_iced)), {'milk': 200000, 'ice': 150000});
    expect(b.usage(_line(_iced, [_extraMilk, _oatMilk, _lessIce], 2)), {
      'oat': 400000,
      'milk': 60000,
      'ice': 150000,
    });
    // A swap for something the drink does not have changes nothing.
    expect(b.usage(_line(_hot, [_lessIce])), {'milk': 250000});
  });

  test('a cost is only given when everything in it is known', () {
    final b = _book();
    expect(b.costOfLine(_line(_hot)), const Money.pesos(25));
    expect(b.costOfLine(_line(_hot, [_oatMilk], 2)), const Money.pesos(100));
    expect(b.costOfLine(_line(_iced)), isNull, reason: 'ice has no price');
    expect(
      b.costOfLine(_line(_hot, [_syrup])),
      isNull,
      reason: 'nobody said what the paid syrup uses',
    );
  });

  test('a delivery averages the price of what is really on the shelf', () {
    const beans = Ingredient(
      id: 'b',
      name: 'Beans',
      unit: _g,
      onHand: 1000000,
      cost: Money.pesos(800),
    );
    Money after(Ingredient i) => i.costAfter(1000000, const Money.pesos(1000));
    expect(after(beans), const Money.pesos(900));
    expect(after(beans.copyWith(onHand: 0)), const Money.pesos(1000));
    // A shelf below zero is a wrong count, not free stock.
    expect(after(beans.copyWith(onHand: -500000)), const Money.pesos(1000));
    const unpriced = Ingredient(
      id: 'b',
      name: 'Beans',
      unit: _g,
      onHand: 1000000,
    );
    expect(
      after(unpriced),
      const Money.pesos(1000),
      reason: 'what had no price is left out of the average',
    );
  });

  test('buys up to the target in whole packs', () {
    Ingredient milk(int left, {int? pack = 1000000}) => Ingredient(
      id: 'm',
      name: 'Milk',
      unit: _ml,
      onHand: left,
      lowAt: 2000000,
      target: 6000000,
      packSize: pack,
    );
    expect(milk(2500000).toBuy, 0);
    expect(milk(1500000).toBuy, 5000000);
    expect(milk(1500000, pack: null).toBuy, 4500000);
    expect(milk(-500000).toBuy, 7000000);
  });

  group('running out', () {
    MenuCatalog menu() => MenuCatalog(
      categories: [
        const MenuCategory(
          id: 'c',
          name: 'Coffee',
          station: Station.bar,
          items: [_latte],
        ),
      ],
      modifierGroups: const {
        'milk': ModifierGroup(
          id: 'milk',
          name: 'Milk',
          modifiers: [_oatMilk, _extraMilk],
        ),
      },
    );

    test('stops nothing unless the owner chose that', () {
      final m = menu();
      expect(_book(oat: -5000).asSold(m), same(m));
    });

    test('takes only the add-on that needs it off sale', () {
      final m = _book(oat: 0, stop: true).asSold(menu());
      final [oat, splash] = m.modifierGroups['milk']!.modifiers;
      expect((oat.soldOut, splash.soldOut), (true, false));
      expect(m.items.single.canSell, isTrue);
    });

    test('takes sizes off sale, and the item once every size is out', () {
      RecipeBook book(int milk) => RecipeBook(
        ingredients: {
          'milk': Ingredient(
            id: 'milk',
            name: 'Milk',
            unit: _ml,
            onHand: milk,
            autoSoldOut: true,
          ),
        },
        recipes: _book().recipes,
      );
      final some = book(220000).asSold(menu()).items.single;
      expect(some.variants.map((v) => v.soldOut), [false, true]);
      expect(some.canSell, isTrue);
      expect(book(10).asSold(menu()).items.single.canSell, isFalse);
    });
  });

  test('profit takes VAT only on the money that was kept', () {
    final day = DateTime(2026, 12, 11);
    final r =
        SalesReport.between(day, day)
          ..sales = const Money.pesos(1120)
          ..vatAmount = const Money.pesos(120)
          ..refunded = const Money.pesos(560)
          ..costOfGoods = const Money.pesos(200)
          ..wasted = const Money.pesos(50)
          ..expensesTotal = const Money.pesos(400)
          ..stockBought = const Money.pesos(300);
    // 560 kept, 60 of it VAT; only ₱100 of the expenses were not stock.
    expect(r.estimatedProfit, const Money.pesos(150));
    expect(SalesReport.between(day, day).estimatedProfit, Money.zero);
  });

  test('menu places compare items fairly, and wait for enough sales', () {
    ItemSales item(String id, int n, int margin) =>
        ItemSales(id, id, 'c')
          ..costedQuantity = n
          ..costedSales = Money.pesos(margin * n);
    final items = [
      item('star', 40, 100),
      item('steady', 40, 20),
      item('hidden', 5, 120),
      item('rethink', 5, 10),
    ];
    expect(menuPlaces(items).map((k, v) => MapEntry(k, v.single.itemId)), {
      MenuPlace.star: 'star',
      MenuPlace.steady: 'steady',
      MenuPlace.hidden: 'hidden',
      MenuPlace.rethink: 'rethink',
    });
    expect(menuPlaces(items.take(3)), isEmpty);
    expect(menuPlaces([for (final i in items) item(i.itemId, 3, 5)]), isEmpty);
  });
}
