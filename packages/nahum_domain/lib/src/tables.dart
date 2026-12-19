import 'money.dart';
import 'order.dart';

/// Parts of the café a table can be in.
enum TableArea {
  indoor('Indoor'),
  studyCorner('Study corner'),
  outdoor('Outdoor');

  const TableArea(this.label);
  final String label;
}

/// A table on the floor plan.
final class CafeTable {
  CafeTable({
    required this.id,
    required String name,
    required this.area,
    this.seats = 2,
    this.minimumSpend,
  }) : name = name.trim() {
    if (this.name.isEmpty) throw ArgumentError('A table needs a name');
    if (seats < 1) throw ArgumentError.value(seats, 'seats');
    if (minimumSpend != null && minimumSpend!.isNegative) {
      throw ArgumentError.value(minimumSpend, 'minimumSpend');
    }
  }

  final String id;
  final String name;
  final TableArea area;
  final int seats;

  /// For long study sessions: what the table is asked to spend.
  final Money? minimumSpend;
}

/// Guests at a table, from when they sat down until the table is cleared.
final class TableSession {
  const TableSession({
    required this.id,
    required this.tableId,
    required this.startedAt,
    this.endedAt,
  });

  final String id;
  final String tableId;
  final DateTime startedAt;
  final DateTime? endedAt;

  bool get isOpen => endedAt == null;

  Duration seatedFor(DateTime now) => now.difference(startedAt);
}

/// A seated table with its orders, for the floor plan.
final class TableStatus {
  const TableStatus({
    required this.table,
    this.session,
    this.orders = const [],
  });

  final CafeTable table;
  final TableSession? session;

  /// Orders placed during the open session, not voided.
  final List<Order> orders;

  bool get isFree => session == null;
  Money get spent => Money.sum(orders.map((o) => o.total));
  Money get unpaid => Money.sum(orders.map((o) => o.balance));

  /// How far short of the minimum spend; zero when met or none is set.
  Money get belowMinimum {
    final min = table.minimumSpend;
    if (min == null || spent >= min) return Money.zero;
    return min - spent;
  }

  /// Every order paid: the table can be cleared.
  bool get settled => unpaid.isZero;
}

/// "1 h 05 min", "12 min".
String formatSeated(Duration d) {
  final m = d.inMinutes;
  if (m < 60) return '$m min';
  return '${m ~/ 60} h ${(m % 60).toString().padLeft(2, '0')} min';
}
