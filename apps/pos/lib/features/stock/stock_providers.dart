import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../common/range_bar.dart';
import '../../data/ids.dart';
import '../../data/providers.dart';
import '../audit/audit.dart';
import '../expenses/expense_providers.dart';
import '../money/money_providers.dart';
import '../reports/report_providers.dart';
import '../staff/staff_providers.dart';

/// Every ingredient, recipe and price.
final recipeBookProvider = FutureProvider<RecipeBook>(
  (ref) => ref.watch(databaseProvider).recipeBook(),
);

final suppliersProvider = FutureProvider<List<Supplier>>(
  (ref) => ref.watch(databaseProvider).supplierList(),
);

final stockHistoryProvider = FutureProvider.family<List<StockMovement>, String>(
  (ref, id) => ref.watch(databaseProvider).stockHistory(id),
);

final priceHistoryProvider = FutureProvider.family<List<PricePoint>, String>(
  (ref, id) => ref.watch(databaseProvider).priceHistory(id),
);

final stockRangeProvider = NotifierProvider<ReportRangeChoice, ReportRange>(
  ReportRangeChoice.new,
);

final stockUseProvider = FutureProvider<Map<String, IngredientUse>>((ref) {
  final r = ref.watch(stockRangeProvider);
  return ref.watch(databaseProvider).stockUse(r.from, r.to);
});

/// Reloads everything that shows stock.
void refreshStock(Ref ref) {
  ref
    ..invalidate(recipeBookProvider)
    ..invalidate(stockHistoryProvider)
    ..invalidate(priceHistoryProvider)
    ..invalidate(stockUseProvider);
}

final stockActionsProvider = Provider<StockActions>(StockActions.new);

/// Changes to stock and recipes: saved, logged, and the screens refreshed.
class StockActions {
  StockActions(this._ref);

  final Ref _ref;

  PosDatabase get _db => _ref.read(databaseProvider);
  DateTime get _now => _ref.read(clockProvider)();
  String? get _staff => _ref.read(currentStaffProvider)?.id;

  Future<void> _log(AuditAction action, String what, {Money? amount}) =>
      _ref.read(auditProvider).record(action, what, amount: amount);

  Future<void> saveIngredient(Ingredient i, {Ingredient? before}) async {
    await _db.saveIngredient(i, at: _now, staffId: _staff);
    refreshStock(_ref);
    final cost = i.cost;
    await _log(
      AuditAction.stockChanged,
      before == null
          ? 'Added ${i.name}'
          : cost != before.cost && cost != null
          ? '${i.name}: price is now ${_priceOf(i, cost)}'
          : 'Changed ${i.name}',
    );
  }

  /// Adds plain names to start from. Nothing about amounts or prices is
  /// guessed.
  Future<void> addCommon(List<Ingredient> common) async {
    for (final i in common) {
      await _db.saveIngredient(i, at: _now, staffId: _staff);
    }
    refreshStock(_ref);
    await _log(
      AuditAction.stockChanged,
      'Added ${common.length} common ingredients',
    );
  }

  Future<void> removeIngredient(Ingredient i) async {
    await _db.removeIngredient(i.id);
    refreshStock(_ref);
    await _log(AuditAction.stockChanged, 'Removed ${i.name}');
  }

  Future<void> receive({
    required List<DeliveryLine> lines,
    required Supplier? supplier,
    required bool fromDrawer,
  }) async {
    final total = Money.sum(lines.map((l) => l.paid));
    final from = supplier == null ? 'Delivery' : 'Delivery, ${supplier.name}';
    await _db.receiveDelivery(
      id: newId(),
      at: _now,
      lines: lines,
      supplierName: supplier?.name,
      staffId: _staff,
      // Free samples are stock, but not an expense.
      expense: total.isZero
          ? null
          : Expense(
              id: newId(),
              at: _now,
              category: ExpenseCategory.ingredients,
              description: from,
              amount: total,
              fromDrawer: fromDrawer,
              staffId: _staff,
            ),
    );
    refreshStock(_ref);
    _ref
      ..invalidate(expensesProvider)
      ..invalidate(moneySummaryProvider)
      ..invalidate(reportProvider);
    await _log(
      AuditAction.stockReceived,
      '$from: ${lines.length} item${lines.length == 1 ? '' : 's'}',
      amount: total,
    );
  }

  Future<void> waste(Ingredient i, int amount, String reason) async {
    final worth = await _db.wasteStock(
      i.id,
      amount,
      at: _now,
      reason: reason,
      staffId: _staff,
    );
    refreshStock(_ref);
    _ref.invalidate(reportProvider);
    await _log(
      AuditAction.stockWasted,
      '${i.unit.format(amount)} of ${i.name}: $reason',
      amount: worth.isZero ? null : worth,
    );
  }

  /// Returns how far each was off.
  Future<Map<String, int>> count(
    Map<String, int> counted,
    RecipeBook book,
  ) async {
    final off = await _db.countStock(counted, at: _now, staffId: _staff);
    refreshStock(_ref);
    await _log(
      AuditAction.stockCounted,
      [
        'Counted ${counted.length} item${counted.length == 1 ? '' : 's'}',
        for (final MapEntry(key: id, value: by) in off.entries)
          if (book.ingredients[id] case final i?)
            '${i.name} ${by > 0 ? '+' : ''}${i.unit.format(by)}',
      ].join('. '),
    );
    return off;
  }

  Future<void> makeBatch(Ingredient i, int amount) async {
    await _db.makeBatch(i.id, amount, at: _now, staffId: _staff);
    refreshStock(_ref);
  }

  Future<void> saveRecipe(
    MenuItem item,
    Variant size,
    List<RecipePart> parts,
  ) async {
    await _db.saveRecipe(item.id, size.id, parts);
    refreshStock(_ref);
    await _log(
      AuditAction.stockChanged,
      '${parts.isEmpty ? 'Removed the recipe of' : 'Changed the recipe of'} '
      '${item.name}, ${size.name}',
    );
  }

  Future<void> saveAddOn(Modifier m, List<AddOnPart> parts) async {
    await _db.saveAddOn(m.id, parts);
    refreshStock(_ref);
    await _log(AuditAction.stockChanged, 'Changed what ${m.name} uses');
  }

  Future<void> saveSupplier(Supplier s) async {
    await _db.saveSupplier(s);
    _ref.invalidate(suppliersProvider);
  }

  Future<void> removeSupplier(Supplier s) async {
    await _db.removeSupplier(s.id);
    _ref.invalidate(suppliersProvider);
    refreshStock(_ref);
    await _log(AuditAction.stockChanged, 'Removed supplier ${s.name}');
  }
}

/// A price the way people say it: per kilo, per litre or per piece.
String _priceOf(Ingredient i, Money cost) => priceText(i.unit, cost);

String priceText(StockUnit unit, Money cost) => unit == StockUnit.piece
    ? '${cost.scale(1, 1000).format()} each'
    : '${cost.format()} per ${unit.bigSymbol}';
