import 'allergen.dart';
import 'menu.dart';
import 'money.dart';

/// A menu category, e.g. "Matcha Series".
final class MenuCategory {
  const MenuCategory({
    required this.id,
    required this.name,
    required this.station,
    required this.items,
  });

  final String id;
  final String name;
  final Station station;
  final List<MenuItem> items;

  MenuCategory copyWith({
    String? name,
    Station? station,
    List<MenuItem>? items,
  }) {
    final s = station ?? this.station;
    return MenuCategory(
      id: id,
      name: name ?? this.name,
      station: s,
      // Items are made at their category's station.
      items: [for (final i in items ?? this.items) i.copyWith(station: s)],
    );
  }
}

/// The whole menu: categories, items and the modifier groups they use.
final class MenuCatalog {
  MenuCatalog({required this.categories, required this.modifierGroups}) {
    final ids = <String>{};
    for (final item in items) {
      if (!ids.add(item.id)) {
        throw FormatException('Duplicate menu item id "${item.id}"');
      }
      if (item.variants.isEmpty) {
        throw FormatException('Menu item "${item.id}" has no variants');
      }
      final upsell = item.upsellItemId;
      if (upsell != null && !items.any((i) => i.id == upsell)) {
        throw FormatException(
          'Menu item "${item.id}" suggests unknown item "$upsell"',
        );
      }
      for (final groupId in item.modifierGroupIds) {
        if (!modifierGroups.containsKey(groupId)) {
          throw FormatException(
            'Menu item "${item.id}" uses unknown modifier group "$groupId"',
          );
        }
      }
    }
  }

  /// Reads the seed format written by `tool/generate_menu_seed.mjs`.
  factory MenuCatalog.fromJson(Map<String, Object?> json) {
    final groups = <String, ModifierGroup>{
      for (final g in _list(json, 'modifierGroups'))
        _str(g, 'id'): ModifierGroup(
          id: _str(g, 'id'),
          name: _str(g, 'name'),
          minSelected: _int(g, 'minSelected'),
          maxSelected: _int(g, 'maxSelected'),
          icedOnly: g['icedOnly'] == true,
          modifiers: [
            for (final m in _list(g, 'modifiers'))
              Modifier(
                id: _str(m, 'id'),
                name: _str(m, 'name'),
                price: Money(_int(m, 'price')),
              ),
          ],
        ),
    };
    final categories = [
      for (final c in _list(json, 'categories'))
        MenuCategory(
          id: _str(c, 'id'),
          name: _str(c, 'name'),
          station: Station.values.byName(_str(c, 'station')),
          items: [
            for (final i in _list(c, 'items'))
              MenuItem(
                id: _str(i, 'id'),
                name: _str(i, 'name'),
                categoryId: _str(c, 'id'),
                station: Station.values.byName(_str(c, 'station')),
                comingSoon: i['comingSoon'] == true,
                soldOut: i['soldOut'] == true,
                favourite: i['favourite'] == true,
                upsellItemId: i['upsellItemId'] as String?,
                photo: i['photo'] as String?,
                allergens: switch (i['allergens']) {
                  final List<Object?> names => {
                    for (final a in Allergen.values)
                      if (names.contains(a.name)) a,
                  },
                  _ => null,
                },
                served: switch (i['served']) {
                  {
                    'from': final int from,
                    'to': final int to,
                    'days': final List<Object?> days,
                  } =>
                    ServedHours(
                      from: from,
                      to: to,
                      days: days.cast<int>().toSet(),
                    ),
                  _ => null,
                },
                planned: switch (i['planned']) {
                  {
                    'from': final String from,
                    'prices': final Map<String, Object?> prices,
                  } =>
                    PlannedPrices(
                      from: DateTime.parse(from),
                      prices: {
                        for (final MapEntry(:key, :value) in prices.entries)
                          key: Money(value! as int),
                      },
                    ),
                  _ => null,
                },
                modifierGroupIds: [
                  for (final id in (i['modifierGroupIds'] as List? ?? []))
                    id as String,
                ],
                variants: [
                  for (final v in _list(i, 'variants'))
                    Variant(
                      id: _str(v, 'id'),
                      name: _str(v, 'name'),
                      price: Money(_int(v, 'price')),
                    ),
                ],
              ),
          ],
        ),
    ];
    return MenuCatalog(categories: categories, modifierGroups: groups);
  }

  final List<MenuCategory> categories;
  final Map<String, ModifierGroup> modifierGroups;

  /// The same format [MenuCatalog.fromJson] reads, for saving the menu.
  Map<String, Object?> toJson() => {
    'modifierGroups': [
      for (final g in modifierGroups.values)
        {
          'id': g.id,
          'name': g.name,
          'minSelected': g.minSelected,
          'maxSelected': g.maxSelected,
          if (g.icedOnly) 'icedOnly': true,
          'modifiers': [
            for (final m in g.modifiers)
              {'id': m.id, 'name': m.name, 'price': m.price.centavos},
          ],
        },
    ],
    'categories': [
      for (final c in categories)
        {
          'id': c.id,
          'name': c.name,
          'station': c.station.name,
          'items': [
            for (final i in c.items)
              {
                'id': i.id,
                'name': i.name,
                if (i.comingSoon) 'comingSoon': true,
                if (i.soldOut) 'soldOut': true,
                if (i.favourite) 'favourite': true,
                if (i.upsellItemId != null) 'upsellItemId': i.upsellItemId,
                if (i.photo != null) 'photo': i.photo,
                if (i.allergens case final a?)
                  'allergens': [for (final x in a) x.name],
                if (i.served case final s?)
                  'served': {
                    'from': s.from,
                    'to': s.to,
                    'days': [...s.days],
                  },
                if (i.planned case final p?)
                  'planned': {
                    'from': p.from.toIso8601String().substring(0, 10),
                    'prices': {
                      for (final MapEntry(:key, :value) in p.prices.entries)
                        key: value.centavos,
                    },
                  },
                'modifierGroupIds': i.modifierGroupIds,
                'variants': [
                  for (final v in i.variants)
                    {'id': v.id, 'name': v.name, 'price': v.price.centavos},
                ],
              },
          ],
        },
    ],
  };

  MenuItem? item(String id) => items.where((i) => i.id == id).firstOrNull;

  MenuCategory? category(String id) =>
      categories.where((c) => c.id == id).firstOrNull;

  // Editing. Each returns a new catalog; the rules above are checked again.

  /// Adds a category at the end, or replaces the one with the same id.
  MenuCatalog withCategory(MenuCategory category) {
    final i = categories.indexWhere((c) => c.id == category.id);
    return MenuCatalog(
      categories: [
        for (final c in categories) c.id == category.id ? category : c,
        if (i < 0) category,
      ],
      modifierGroups: modifierGroups,
    );
  }

  /// Removes an empty category.
  MenuCatalog withoutCategory(String id) {
    final c = category(id);
    if (c == null) return this;
    if (c.items.isNotEmpty) {
      throw StateError('Move or remove the items in ${c.name} first');
    }
    return MenuCatalog(
      categories: [
        for (final x in categories)
          if (x.id != id) x,
      ],
      modifierGroups: modifierGroups,
    );
  }

  /// Moves a category up (-1) or down (+1) on the register.
  MenuCatalog moveCategory(String id, int by) {
    final list = [...categories];
    final i = list.indexWhere((c) => c.id == id);
    final to = (i + by).clamp(0, list.length - 1);
    if (i < 0 || to == i) return this;
    list.insert(to, list.removeAt(i));
    return MenuCatalog(categories: list, modifierGroups: modifierGroups);
  }

  /// Adds an item to the end of its category, or replaces it in place
  /// (moving it if its category changed).
  MenuItem _fitted(MenuItem item) {
    final c = category(item.categoryId);
    if (c == null) {
      throw ArgumentError('Unknown category "${item.categoryId}"');
    }
    return item.copyWith(station: c.station);
  }

  MenuCatalog withItem(MenuItem item) {
    final fitted = _fitted(item);
    final old = this.item(item.id);
    return MenuCatalog(
      categories: [
        for (final c in categories)
          if (c.id == fitted.categoryId)
            c.copyWith(
              items:
                  old != null && old.categoryId == c.id
                      ? [for (final i in c.items) i.id == item.id ? fitted : i]
                      : [...c.items, fitted],
            )
          else if (old != null && c.id == old.categoryId)
            c.copyWith(
              items: [
                for (final i in c.items)
                  if (i.id != item.id) i,
              ],
            )
          else
            c,
      ],
      modifierGroups: modifierGroups,
    );
  }

  /// Removes an item; other items stop suggesting it.
  MenuCatalog withoutItem(String id) => MenuCatalog(
    categories: [
      for (final c in categories)
        c.copyWith(
          items: [
            for (final i in c.items)
              if (i.id != id)
                i.upsellItemId == id ? i.copyWith(upsellItemId: () => null) : i,
          ],
        ),
    ],
    modifierGroups: modifierGroups,
  );

  /// Flips "sold out" for today, from the register or the menu editor.
  MenuCatalog withSoldOut(String itemId, bool soldOut) {
    final i = item(itemId);
    if (i == null) throw ArgumentError('Unknown item "$itemId"');
    return withItem(i.copyWith(soldOut: soldOut));
  }

  /// Every item back on sale, e.g. at the start of a new day.
  MenuCatalog withNothingSoldOut() => MenuCatalog(
    categories: [
      for (final c in categories)
        c.copyWith(
          items: [for (final i in c.items) i.copyWith(soldOut: false)],
        ),
    ],
    modifierGroups: modifierGroups,
  );

  MenuCatalog _mapItems(MenuItem Function(MenuItem) change) => MenuCatalog(
    categories: [
      for (final c in categories)
        c.copyWith(items: [for (final i in c.items) change(i)]),
    ],
    modifierGroups: modifierGroups,
  );

  /// The menu as served at [now] on the business day [day].
  MenuCatalog servedAt(DateTime now, DateTime day) =>
      items.every((i) => i.served == null)
          ? this
          : _mapItems((i) {
            final hours = i.served;
            return hours == null || hours.isOpen(now, day)
                ? i
                : i.copyWith(notNow: () => hours.label);
          });

  /// Planned prices whose day has come, put in place. The same catalog when
  /// there are none.
  MenuCatalog withPricesDue(DateTime day) {
    bool due(MenuItem i) => i.planned != null && !i.planned!.from.isAfter(day);
    if (!items.any(due)) return this;
    return _mapItems(
      (i) =>
          !due(i)
              ? i
              : i.copyWith(
                planned: () => null,
                variants: [
                  for (final v in i.variants)
                    Variant(
                      id: v.id,
                      name: v.name,
                      price: i.planned!.prices[v.id] ?? v.price,
                    ),
                ],
              ),
    );
  }

  MenuCatalog withGroup(ModifierGroup group) => MenuCatalog(
    categories: categories,
    modifierGroups: {...modifierGroups, group.id: group},
  );

  /// Removes a modifier group no item uses.
  MenuCatalog withoutGroup(String id) {
    final users = [
      for (final i in items)
        if (i.modifierGroupIds.contains(id)) i,
    ];
    if (users.isNotEmpty) {
      throw StateError(
        'Used by ${users.length} item${users.length == 1 ? '' : 's'}, '
        'e.g. ${users.first.name}',
      );
    }
    return MenuCatalog(
      categories: categories,
      modifierGroups: {...modifierGroups}..remove(id),
    );
  }

  Iterable<MenuItem> get items => categories.expand((c) => c.items);

  List<ModifierGroup> groupsFor(MenuItem item) => [
    for (final id in item.modifierGroupIds) modifierGroups[id]!,
  ];

  /// Case- and accent-insensitive search on item names.
  List<MenuItem> search(String query) {
    final q = _fold(query.trim());
    if (q.isEmpty) return const [];
    return [
      for (final item in items)
        if (_fold(item.name).contains(q)) item,
    ];
  }
}

/// What changed between two versions of the menu, in plain words for the
/// activity log, with old and new prices.
List<String> menuChanges(MenuCatalog before, MenuCatalog after) {
  final changes = <String>[];
  void prices(
    String name,
    Map<String, ({String name, Money price})> old,
    Map<String, ({String name, Money price})> now,
  ) {
    for (final MapEntry(:key, :value) in now.entries) {
      final was = old[key];
      if (was == null) {
        changes.add('$name: added ${value.name}, ${value.price.format()}');
      } else if (was.price != value.price) {
        changes.add(
          '$name, ${value.name}: '
          '${was.price.format()} to ${value.price.format()}',
        );
      } else if (was.name != value.name) {
        changes.add('$name: ${was.name} is now ${value.name}');
      }
    }
    for (final MapEntry(:key, :value) in old.entries) {
      if (!now.containsKey(key)) changes.add('$name: removed ${value.name}');
    }
  }

  for (final i in after.items) {
    final was = before.item(i.id);
    if (was == null) {
      changes.add(
        'Added ${i.name}, ${[for (final v in i.variants) '${i.variants.length > 1 ? '${v.name} ' : ''}${v.price.format()}'].join(', ')}',
      );
      continue;
    }
    if (was.name != i.name) changes.add('${was.name} is now ${i.name}');
    if (was.categoryId != i.categoryId) {
      changes.add('${i.name}: moved to ${after.category(i.categoryId)!.name}');
    }
    prices(
      i.name,
      {for (final v in was.variants) v.id: (name: v.name, price: v.price)},
      {for (final v in i.variants) v.id: (name: v.name, price: v.price)},
    );
    if (was.soldOut != i.soldOut) {
      changes.add('${i.name}: ${i.soldOut ? 'sold out' : 'back on sale'}');
    }
    final contains = i.allergens;
    if (contains != null &&
        (was.allergens == null ||
            was.allergens!.length != contains.length ||
            !was.allergens!.containsAll(contains))) {
      changes.add(
        '${i.name}: contains '
        '${contains.isEmpty ? 'no listed allergens' : allergenWords(contains)}',
      );
    } else if (contains == null && was.allergens != null) {
      changes.add('${i.name}: allergens no longer listed');
    }
    if (was.served != i.served) {
      changes.add(
        '${i.name}: ${i.served == null ? 'served all day' : 'served ${i.served!.label}'}',
      );
    }
    if (i.planned case final p? when !identical(p, was.planned)) {
      final day = p.from.toIso8601String().substring(0, 10);
      for (final v in i.variants) {
        final next = p.prices[v.id];
        final before = was.planned?.prices[v.id];
        if (next == null || (next == before && was.planned!.from == p.from)) {
          continue;
        }
        changes.add('${i.name}, ${v.name}: ${next.format()} from $day');
      }
    } else if (i.planned == null &&
        (was.planned?.prices.entries.any(
              (e) => i.variants.any((v) => v.id == e.key && v.price != e.value),
            ) ??
            false)) {
      changes.add('${i.name}: planned prices dropped');
    }
    if (was.comingSoon != i.comingSoon) {
      changes.add('${i.name}: ${i.comingSoon ? 'coming soon' : 'now on sale'}');
    }
  }
  for (final i in before.items) {
    if (after.item(i.id) == null) changes.add('Removed ${i.name}');
  }
  for (final c in after.categories) {
    final was = before.category(c.id);
    if (was == null) changes.add('Added category ${c.name}');
    if (was != null && was.name != c.name) {
      changes.add('Category ${was.name} is now ${c.name}');
    }
  }
  for (final c in before.categories) {
    if (after.category(c.id) == null) {
      changes.add('Removed category ${c.name}');
    }
  }
  for (final g in after.modifierGroups.values) {
    final was = before.modifierGroups[g.id];
    if (was == null) {
      changes.add('Added add-on group ${g.name}');
      continue;
    }
    if (was.name != g.name) changes.add('${was.name} is now ${g.name}');
    prices(
      g.name,
      {for (final m in was.modifiers) m.id: (name: m.name, price: m.price)},
      {for (final m in g.modifiers) m.id: (name: m.name, price: m.price)},
    );
  }
  for (final g in before.modifierGroups.values) {
    if (!after.modifierGroups.containsKey(g.id)) {
      changes.add('Removed add-on group ${g.name}');
    }
  }
  return changes;
}

String _fold(String s) => s
    .toLowerCase()
    .replaceAll('é', 'e')
    .replaceAll('’', "'")
    .replaceAll(RegExp(r'\s+'), ' ');

List<Map<String, Object?>> _list(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! List) throw FormatException('"$key" must be a list');
  return value.cast<Map<String, Object?>>();
}

String _str(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String) throw FormatException('"$key" must be a string');
  return value;
}

int _int(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! int) throw FormatException('"$key" must be an integer');
  return value;
}
