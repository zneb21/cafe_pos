import 'dart:convert';

import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

MenuCatalog _menu() => MenuCatalog(
  modifierGroups: const {},
  categories: const [
    MenuCategory(
      id: 'coffee',
      name: 'Coffee',
      station: Station.bar,
      items: [
        MenuItem(
          id: 'latte',
          name: 'Café Latte',
          categoryId: 'coffee',
          variants: [
            Variant(id: 's', name: 'Small', price: Money.pesos(100)),
            Variant(id: 'l', name: 'Large', price: Money.pesos(120)),
          ],
        ),
        MenuItem(
          id: 'brew',
          name: 'Brew, "house"',
          categoryId: 'coffee',
          variants: [Variant(id: 'r', name: 'Regular', price: Money.pesos(80))],
        ),
      ],
    ),
  ],
);

MenuItem _latte(MenuCatalog m) => m.item('latte')!;

void main() {
  group('allergens', () {
    test('are found in what staff type', () {
      expect(Allergen.namedIn('Peanuts'), {Allergen.peanut});
      expect(Allergen.namedIn('nuts, EGGS'), {
        Allergen.peanut,
        Allergen.treeNut,
        Allergen.egg,
      });
      expect(Allergen.namedIn('seafood'), {Allergen.fish, Allergen.shellfish});
      expect(Allergen.namedIn('hipon at gatas'), {
        Allergen.shellfish,
        Allergen.milk,
      });
      expect(Allergen.namedIn('coconut'), isEmpty);
      expect(Allergen.namedIn(''), isEmpty);
    });

    test('read well', () {
      expect(
        allergenWords({Allergen.wheat, Allergen.milk, Allergen.egg}),
        'milk, egg and wheat',
      );
    });
  });

  test('everything new survives saving, and nobody-said is not none', () {
    final from = DateTime(2027, 1, 5);
    final m = _menu();
    final full = m.withItem(
      _latte(m).copyWith(
        photo: () => 'menu-1.jpg',
        allergens: () => {Allergen.milk},
        served: () => const ServedHours(from: 360, to: 660, days: {6, 7}),
        planned:
            () => PlannedPrices(
              from: from,
              prices: {'s': const Money.pesos(110)},
            ),
        notNow: () => 'never saved',
      ),
    );
    final back = MenuCatalog.fromJson(
      jsonDecode(jsonEncode(full.toJson())) as Map<String, Object?>,
    );
    final latte = _latte(back);
    expect(latte.photo, 'menu-1.jpg');
    expect(latte.allergens, {Allergen.milk});
    expect(latte.served!.label, '6 AM to 11 AM, Sat and Sun');
    expect(latte.planned!.from, from);
    expect(latte.planned!.prices, {'s': const Money.pesos(110)});
    expect(latte.notNow, isNull);
    expect(back.item('brew')!.allergens, isNull);
    final none = m.withItem(_latte(m).copyWith(allergens: () => {}));
    expect(
      _latte(
        MenuCatalog.fromJson(
          jsonDecode(jsonEncode(none.toJson())) as Map<String, Object?>,
        ),
      ).allergens,
      isEmpty,
    );
  });

  group('serving hours', () {
    final friday = DateTime(2026, 12, 11);
    bool open(ServedHours h, int hour, [int minute = 0]) =>
        h.isOpen(DateTime(2026, 12, 11, hour, minute), friday);

    test('include the start and not the end', () {
      const h = ServedHours(from: 360, to: 660);
      expect(open(h, 5, 59), isFalse);
      expect(open(h, 6), isTrue);
      expect(open(h, 10, 59), isTrue);
      expect(open(h, 11), isFalse);
    });

    test('go past midnight, on the night they began', () {
      const h = ServedHours(from: 22 * 60, to: 2 * 60, days: {DateTime.friday});
      expect(h.isOpen(DateTime(2026, 12, 12, 1), friday), isTrue);
      expect(
        h.isOpen(DateTime(2026, 12, 13, 1), DateTime(2026, 12, 12)),
        isFalse,
      );
    });

    test('take an item off sale and say why', () {
      final m = _menu();
      final set = m.withItem(
        _latte(m).copyWith(served: () => const ServedHours(from: 360, to: 660)),
      );
      final night = set.servedAt(DateTime(2026, 12, 11, 20), friday);
      expect(_latte(night).canSell, isFalse);
      expect(_latte(night).notNow, '6 AM to 11 AM');
      expect(night.item('brew')!.canSell, isTrue);
      expect(
        _latte(set.servedAt(DateTime(2026, 12, 11, 7), friday)).canSell,
        isTrue,
      );
    });
  });

  test('planned prices start on their day, once', () {
    final m = _menu();
    final set = m.withItem(
      _latte(m).copyWith(
        planned:
            () => PlannedPrices(
              from: DateTime(2027, 1, 5),
              prices: {'s': const Money.pesos(110), 'gone': Money.zero},
            ),
      ),
    );
    expect(menuChanges(m, set), ['Café Latte, Small: ₱110.00 from 2027-01-05']);
    expect(set.withPricesDue(DateTime(2027, 1, 4)), same(set));
    // Closed on the 5th: they start on the next day opened.
    final due = set.withPricesDue(DateTime(2027, 1, 6));
    expect(_latte(due).variant('s').price, const Money.pesos(110));
    expect(_latte(due).variant('l').price, const Money.pesos(120));
    expect(_latte(due).planned, isNull);
    expect(menuChanges(set, due), ['Café Latte, Small: ₱100.00 to ₱110.00']);
    expect(menuChanges(set, m), ['Café Latte: planned prices dropped']);
  });

  group('menu spreadsheet', () {
    test('saved and loaded again changes nothing', () {
      final m = _menu();
      final r = importMenu(m, '\uFEFF${menuToCsv(m)}');
      expect(r.problems, isEmpty);
      expect(menuChanges(m, r.menu), isEmpty);
    });

    test('changes prices, adds what is new, keeps the rest', () {
      final m = _menu().withItem(
        _latte(_menu()).copyWith(allergens: () => {Allergen.milk}),
      );
      final r = importMenu(
        m,
        'Category;Item;Size;Price;Made at\n'
        'coffee;café latte;small;"₱1,105.50";\n'
        'Coffee;Café Latte;Extra large;150;\n'
        'Meals;Tapa;;180;kitchen\n',
      );
      expect(r.problems, isEmpty);
      expect(menuChanges(m, r.menu), [
        'Café Latte, Small: ₱100.00 to ₱1,105.50',
        'Café Latte: added Extra large, ₱150.00',
        'Added Tapa, ₱180.00',
        'Added category Meals',
      ]);
      expect(_latte(r.menu).allergens, {Allergen.milk});
      expect(r.menu.item('tapa')!.station, Station.kitchen);
      expect(r.menu.item('brew'), isNotNull);
    });

    test('leaves out rows it cannot trust and says why', () {
      final m = _menu();
      final r = importMenu(
        m,
        'Item,Category,Size,Price\n'
        'Café Latte,Coffee,Small,free\n'
        'Café Latte,Coffee,,90\n'
        ',Coffee,,90\n'
        'Café Latte,Coffee,Large,-5\n'
        'Café Latte,Coffee,Large,130\n'
        'Café Latte,Coffee,Large,140\n',
      );
      expect(r.problems, hasLength(5));
      expect(r.problems.first, startsWith('Row 2: Café Latte has no price'));
      expect(r.problems.last, contains('in the file twice'));
      expect(menuChanges(m, r.menu), ['Café Latte, Large: ₱120.00 to ₱130.00']);
    });

    test('says so when it is another file', () {
      expect(() => importMenu(_menu(), ''), throwsFormatException);
      expect(() => importMenu(_menu(), 'a,b\n1,2'), throwsFormatException);
    });

    test('typed formulas stay words', () {
      expect(
        csvRow(['=1+1', '-5.00', '@x', 'a "b"']),
        '\'=1+1,-5.00,\'@x,"a ""b"""',
      );
    });
  });
}
