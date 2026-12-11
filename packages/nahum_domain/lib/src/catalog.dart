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
