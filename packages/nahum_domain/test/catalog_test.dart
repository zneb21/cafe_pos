import 'dart:convert';
import 'dart:io';

import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

void main() {
  test('a category can be added, then changed in place', () {
    final m = MenuCatalog(categories: const [], modifierGroups: const {});
    MenuCategory c(String id, String name) =>
        MenuCategory(id: id, name: name, station: Station.bar, items: const []);
    final two = m.withCategory(c('a', 'A')).withCategory(c('b', 'B'));
    expect(two.categories.map((c) => c.name), ['A', 'B']);
    expect(two.withCategory(c('a', 'Z')).categories.map((c) => c.name), [
      'Z',
      'B',
    ]);
  });

  late MenuCatalog catalog;

  setUpAll(() {
    final file = File('../../data/seed/menu.json');
    catalog = MenuCatalog.fromJson(
      jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
    );
  });

  test('the seed holds the full published menu', () {
    expect(catalog.categories, hasLength(12));
    expect(catalog.items, hasLength(76));
  });

  test('prices match the menu', () {
    final latte = catalog.items.firstWhere((i) => i.id == 'nahum-latte');
    expect(latte.variant('i16').price, const Money.pesos(175));
    expect(latte.variant('i12').price, const Money.pesos(159));
    final americano = catalog.items.firstWhere((i) => i.id == 'americano');
    expect(americano.variant('h8').price, const Money.pesos(89));
  });

  test('sizes that are not offered are left out', () {
    final coco = catalog.items.firstWhere((i) => i.id == 'coco-matcha');
    expect(coco.variants.map((v) => v.id), ['i16', 'i12']);
  });

  test('coming soon items and stations are kept', () {
    final burger = catalog.items.firstWhere(
      (i) => i.id == 'nahum-junior-burger',
    );
    expect(burger.comingSoon, isTrue);
    expect(burger.station, Station.kitchen);
    expect(
      catalog.items.firstWhere((i) => i.id == 'mont-blanc').station,
      Station.bar,
    );
  });

  test('drinks get the milk, add-on and extra groups', () {
    final latte = catalog.items.firstWhere((i) => i.id == 'spanish-latte');
    expect(catalog.groupsFor(latte).map((g) => g.name), [
      'Sweetness',
      'Ice',
      'Milk substitute',
      'Add-ons',
      'More choices',
    ]);
  });

  test('search ignores case and accents', () {
    expect(
      catalog.search('frappe').map((i) => i.name),
      contains('Biscoff Frappé'),
    );
    expect(catalog.search('MATCHA'), hasLength(9));
    expect(catalog.search('  '), isEmpty);
  });

  test('rejects duplicate ids and unknown modifier groups', () {
    const item = MenuItem(
      id: 'x',
      name: 'X',
      categoryId: 'c',
      variants: [Variant(id: 'v', name: 'V', price: Money(1))],
      modifierGroupIds: ['missing'],
    );
    expect(
      () => MenuCatalog(
        categories: const [
          MenuCategory(id: 'c', name: 'C', station: Station.bar, items: [item]),
        ],
        modifierGroups: const {},
      ),
      throwsFormatException,
    );
  });

  test('menuChanges says what changed, with old and new prices', () {
    const v = Variant(id: 'v', name: 'Iced', price: Money.pesos(100));
    const a = MenuItem(id: 'a', name: 'Latte', categoryId: 'c', variants: [v]);
    const b = MenuItem(id: 'b', name: 'Mocha', categoryId: 'c', variants: [v]);
    final before = MenuCatalog(
      categories: const [
        MenuCategory(
          id: 'c',
          name: 'Coffee',
          station: Station.bar,
          items: [a, b],
        ),
      ],
      modifierGroups: const {},
    );
    final after = before
        .withItem(
          a.copyWith(
            variants: const [
              Variant(id: 'v', name: 'Iced', price: Money.pesos(110)),
            ],
          ),
        )
        .withoutItem('b');
    expect(menuChanges(before, before), isEmpty);
    expect(menuChanges(before, after), [
      'Latte, Iced: ₱100.00 to ₱110.00',
      'Removed Mocha',
    ]);
  });
}
