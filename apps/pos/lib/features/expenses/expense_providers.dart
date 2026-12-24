import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../common/day_choice.dart';
import '../../data/ids.dart';
import '../../data/providers.dart';
import '../audit/audit.dart';
import '../money/money_providers.dart';
import '../reports/report_providers.dart';
import '../staff/staff_providers.dart';

final expensesDayProvider = NotifierProvider<DayChoice, DateTime>(
  DayChoice.new,
);

/// The chosen day's expenses, newest first.
final expensesProvider = FutureProvider<List<Expense>>((ref) {
  final db = ref.watch(databaseProvider);
  final day = ref.watch(expensesDayProvider);
  return db.expensesBetween(
    db.businessDay.startOf(day),
    db.businessDay.endOf(day),
  );
});

final expenseActionsProvider = Provider<ExpenseActions>(ExpenseActions.new);

class ExpenseActions {
  ExpenseActions(this._ref);

  final Ref _ref;

  /// Records an expense on the chosen day: now if that is today, or at
  /// noon of an earlier day being caught up.
  Future<void> add({
    required ExpenseCategory category,
    required String description,
    required Money amount,
    required bool fromDrawer,
  }) async {
    final db = _ref.read(databaseProvider);
    final now = _ref.read(clockProvider)();
    final day = _ref.read(expensesDayProvider);
    final at = db.businessDay.dateOf(now) == day
        ? now
        : DateTime(day.year, day.month, day.day, 12);
    await db.addExpense(
      Expense(
        id: newId(),
        at: at,
        category: category,
        description: description,
        amount: amount,
        fromDrawer: fromDrawer,
        staffId: _ref.read(currentStaffProvider)?.id,
      ),
    );
    _refresh();
  }

  Future<void> remove(Expense e) async {
    await _ref.read(databaseProvider).removeExpense(e.id);
    await _ref
        .read(auditProvider)
        .record(
          AuditAction.expenseRemoved,
          '${e.category.label}: ${e.description}'
          '${e.fromDrawer ? ' (from the drawer)' : ''}',
          amount: e.amount,
        );
    _refresh();
  }

  void _refresh() {
    _ref
      ..invalidate(expensesProvider)
      ..invalidate(moneySummaryProvider)
      ..invalidate(reportProvider);
  }
}
