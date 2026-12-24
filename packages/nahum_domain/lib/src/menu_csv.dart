import 'catalog.dart';
import 'menu.dart';
import 'money.dart';

/// A cell for a comma-separated file. Typed words that a spreadsheet would
/// run as a formula stay words.
String csvCell(Object? v) {
  var s = '${v ?? ''}';
  if (v is String &&
      s.startsWith(RegExp('[=+@-]')) &&
      num.tryParse(s) == null) {
    s = "'$s";
  }
  return s.contains(RegExp(r'[",;\r\n]')) ? '"${s.replaceAll('"', '""')}"' : s;
}

String csvRow(List<Object?> cells) => cells.map(csvCell).join(',');

/// Reads a comma- or semicolon-separated file, quotes and all.
List<List<String>> readCsv(String text) {
  final t = text.startsWith('\uFEFF') ? text.substring(1) : text;
  final head = t.split('\n').first;
  final comma =
      ';'.allMatches(head).length > ','.allMatches(head).length ? ';' : ',';
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  void endCell() {
    row.add(cell.toString().trim());
    cell.clear();
  }

  void endRow() {
    endCell();
    if (row.any((c) => c.isNotEmpty)) rows.add(row);
    row = [];
  }

  for (var i = 0; i < t.length; i++) {
    final c = t[i];
    if (quoted) {
      if (c != '"') {
        cell.write(c);
      } else if (i + 1 < t.length && t[i + 1] == '"') {
        cell.write('"');
        i++;
      } else {
        quoted = false;
      }
    } else if (c == '"') {
      quoted = true;
    } else if (c == comma) {
      endCell();
    } else if (c == '\n') {
      endRow();
    } else if (c != '\r') {
      cell.write(c);
    }
  }
  endRow();
  return rows;
}

const _columns = ['Category', 'Item', 'Size', 'Price', 'Made at'];

/// The menu as a spreadsheet: one row for each size and price.
String menuToCsv(MenuCatalog menu) =>
    '${[
      csvRow(_columns),
      for (final c in menu.categories)
        for (final i in c.items)
          for (final v in i.variants) csvRow([c.name, i.name, v.name, (v.price.centavos / 100).toStringAsFixed(2), c.station.name]),
    ].join('\r\n')}\r\n';

/// What a menu spreadsheet would do, before anything is changed.
final class MenuImport {
  const MenuImport({required this.menu, required this.problems});

  final MenuCatalog menu;

  /// Rows that were left out, and why.
  final List<String> problems;
}

/// Works the rows of [text] into [menu]: new prices for what is there, and
/// new categories, items and sizes. What the file leaves out stays as it is.
/// Throws a [FormatException] when it is not a menu spreadsheet.
MenuImport importMenu(MenuCatalog menu, String text) {
  final rows = readCsv(text);
  if (rows.isEmpty) throw const FormatException('The file is empty.');
  String fold(String s) => s.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  final head = [for (final c in rows.first) fold(c)];
  int column(String name) => head.indexOf(name);
  final at = {for (final c in _columns) c: column(c.toLowerCase())};
  if (at['Category']! < 0 || at['Item']! < 0 || at['Price']! < 0) {
    throw const FormatException(
      'The first row must name the columns: Category, Item, Size and Price.',
    );
  }

  final problems = <String>[];
  final seen = <String>{};
  var result = menu;
  for (final (n, row) in rows.indexed.skip(1)) {
    String cell(String name) {
      final i = at[name]!;
      return i < 0 || i >= row.length ? '' : row[i];
    }

    final category = cell('Category');
    final name = cell('Item');
    var size = cell('Size');
    void skip(String why) => problems.add('Row ${n + 1}: $why');
    if (category.isEmpty || name.isEmpty) {
      skip('needs a category and an item.');
      continue;
    }
    final pesos = double.tryParse(
      cell('Price').replaceAll(RegExp(r'[₱,\s]|PHP', caseSensitive: false), ''),
    );
    if (pesos == null || pesos.isNaN || pesos < 0 || pesos > 100000) {
      skip('$name has no price we can read ("${cell('Price')}").');
      continue;
    }
    final price = Money((pesos * 100).round());

    var c =
        result.categories
            .where((c) => fold(c.name) == fold(category))
            .firstOrNull;
    if (c == null) {
      final made =
          Station.values
              .where((s) => s.name == fold(cell('Made at')))
              .firstOrNull;
      c = MenuCategory(
        id: slugId(category, result.categories.map((c) => c.id)),
        name: category,
        station: made ?? Station.bar,
        items: const [],
      );
      result = result.withCategory(c);
    }
    final item = c.items.where((i) => fold(i.name) == fold(name)).firstOrNull;
    if (size.isEmpty) {
      if (item != null && item.variants.length > 1) {
        skip('$name comes in sizes; say which one.');
        continue;
      }
      size = item?.variants.single.name ?? 'Regular';
    }
    if (!seen.add('${fold(category)}|${fold(name)}|${fold(size)}')) {
      skip('$name, $size is in the file twice; the first one counts.');
      continue;
    }
    if (item == null) {
      result = result.withItem(
        MenuItem(
          id: slugId(name, result.items.map((i) => i.id)),
          name: name,
          categoryId: c.id,
          variants: [
            Variant(id: slugId(size, const []), name: size, price: price),
          ],
        ),
      );
      continue;
    }
    final known = item.variants.any((v) => fold(v.name) == fold(size));
    result = result.withItem(
      item.copyWith(
        variants: [
          for (final v in item.variants)
            fold(v.name) == fold(size)
                ? Variant(id: v.id, name: v.name, price: price)
                : v,
          if (!known)
            Variant(
              id: slugId(size, item.variants.map((v) => v.id)),
              name: size,
              price: price,
            ),
        ],
      ),
    );
  }
  return MenuImport(menu: result, problems: problems);
}

/// A readable id from a name, e.g. "Spanish Latte" → "spanish-latte",
/// with a number added if it is already taken.
String slugId(String name, Iterable<String> taken) {
  final base = name
      .toLowerCase()
      .replaceAll('é', 'e')
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  final root = base.isEmpty ? 'item' : base;
  final used = taken.toSet();
  var id = root;
  for (var n = 2; used.contains(id); n++) {
    id = '$root-$n';
  }
  return id;
}
