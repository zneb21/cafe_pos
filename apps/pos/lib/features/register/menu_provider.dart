import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';

/// The menu bundled with the app. Later phases replace this with the
/// on-device database; screens only depend on this provider.
final menuProvider = FutureProvider<MenuCatalog>((ref) async {
  // Decode the bytes here: loadString moves large files to another isolate,
  // which adds a hop for a small file and never finishes in widget tests.
  final bytes = await rootBundle.load('assets/data/menu.json');
  final raw = utf8.decode(bytes.buffer.asUint8List());
  return MenuCatalog.fromJson(jsonDecode(raw) as Map<String, Object?>);
});

/// The category the register is showing.
final selectedCategoryProvider = NotifierProvider<SelectedCategory, String?>(
  SelectedCategory.new,
);

class SelectedCategory extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String id) => state = id;
}

/// Text in the register's search box. Empty means browse by category.
final searchQueryProvider = NotifierProvider<SearchQuery, String>(
  SearchQuery.new,
);

class SearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void set(String query) => state = query;
  void clear() => state = '';
}
