import 'money.dart';

enum ExpenseCategory {
  ingredients('Ingredients'),
  supplies('Supplies'),
  utilities('Utilities'),
  rent('Rent'),
  wages('Wages'),
  repairs('Repairs'),
  other('Other');

  const ExpenseCategory(this.label);
  final String label;
}

/// Money spent running the café.
final class Expense {
  Expense({
    required this.id,
    required this.at,
    required this.category,
    required String description,
    required this.amount,
    required this.fromDrawer,
    this.staffId,
  }) : description = description.trim() {
    if (this.description.isEmpty) {
      throw ArgumentError('Say what it was for');
    }
    if (amount <= Money.zero) {
      throw ArgumentError.value(amount, 'amount', 'must be more than zero');
    }
  }

  final String id;
  final DateTime at;
  final ExpenseCategory category;
  final String description;
  final Money amount;

  /// Paid with cash from the drawer: expected cash goes down.
  final bool fromDrawer;
  final String? staffId;
}
