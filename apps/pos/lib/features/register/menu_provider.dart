import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show FocusNode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../data/providers.dart';
import '../audit/audit.dart';
import '../stock/stock_providers.dart';

/// The menu: as edited in the app, or the bundled Café Nahum menu until
/// it is first changed.
final menuProvider = FutureProvider<MenuCatalog>((ref) async {
  final saved = await ref.watch(databaseProvider).menuJson();
  return MenuCatalog.fromJson(
    jsonDecode(saved ?? await bundledMenuJson()) as Map<String, Object?>,
  );
});

Future<String> bundledMenuJson() async {
  // Decode the bytes here: loadString moves large files to another isolate,
  // which adds a hop for a small file and never finishes in widget tests.
  final bytes = await rootBundle.load('assets/data/menu.json');
  return utf8.decode(bytes.buffer.asUint8List());
}

/// Moves on each minute, for what is served only at some hours.
final minuteProvider = NotifierProvider<Minute, int>(Minute.new);

class Minute extends Notifier<int> {
  @override
  int build() => 0;

  void tick() => state++;
}

/// Every change to the menu goes through here, so it is saved on the
/// device and the register shows it at once.
final menuEditorProvider = Provider<MenuEditor>(MenuEditor.new);

class MenuEditor {
  MenuEditor(this._ref);

  final Ref _ref;

  /// Applies [change] to the current menu and saves it. Throws (and saves
  /// nothing) if the change breaks a menu rule.
  Future<MenuCatalog> update(
    MenuCatalog Function(MenuCatalog) change, {
    bool log = true,
  }) async {
    final current = await _ref.read(menuProvider.future);
    final next = change(current);
    await _ref
        .read(databaseProvider)
        .saveMenuJson(jsonEncode(next.toJson()), _ref.read(clockProvider)());
    await _ref.read(databaseProvider).keepRecipesOf(next);
    _ref
      ..invalidate(menuProvider)
      ..invalidate(recipeBookProvider);
    if (log) {
      for (final what in menuChanges(current, next)) {
        await _ref.read(auditProvider).record(AuditAction.menuChanged, what);
      }
    }
    return next;
  }

  Future<void> setSoldOut(String itemId, bool soldOut) =>
      update((m) => m.withSoldOut(itemId, soldOut));

  Future<void> setFavourite(MenuItem item, bool favourite) =>
      // The saved item, not the register's copy with stock worked in.
      update(
        (m) => m.withItem(
          (m.item(item.id) ?? item).copyWith(favourite: favourite),
        ),
      );

  /// A new day starts with everything back on sale, and with the prices
  /// planned for it.
  Future<void> startDay(DateTime day) async {
    final current = await _ref.read(menuProvider.future);
    if (current.items.any((i) => i.soldOut)) {
      await update((m) => m.withNothingSoldOut(), log: false);
    }
    if (!identical(current.withPricesDue(day), current)) {
      await update((m) => m.withPricesDue(day));
    }
  }
}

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

/// The search box's focus, so a key press anywhere can jump to it.
final searchFocusProvider = Provider<FocusNode>((ref) {
  final node = FocusNode(debugLabel: 'menu search');
  ref.onDispose(node.dispose);
  return node;
});
