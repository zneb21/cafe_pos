import 'order.dart';
import 'order_line.dart';

/// Where an order is on the making queue.
enum PrepStage {
  queued('New'),
  making('Making'),
  ready('Ready'),
  done('Done');

  const PrepStage(this.label);
  final String label;

  /// The stage after this one; done stays done.
  PrepStage get next => this == done ? done : PrepStage.values[index + 1];

  /// The stage before this one, to undo a tap; queued stays queued.
  PrepStage get previous =>
      this == queued ? queued : PrepStage.values[index - 1];
}

/// Lines that are made the same way, counted across orders:
/// "3× Iced Spanish Latte".
final class PrepGroup {
  PrepGroup(this.sample, this.quantity);

  /// One of the lines, for its name, size and extras.
  final OrderLine sample;
  final int quantity;
}

/// Groups identical lines (same item, size and extras) across [orders],
/// most first, then in the order they were first seen.
List<PrepGroup> groupIdentical(
  Iterable<Order> orders, {
  bool Function(OrderLine line)? where,
}) {
  final groups = <String, PrepGroup>{};
  for (final o in orders) {
    for (final l in o.lines) {
      if (where != null && !where(l)) continue;
      final key = [
        l.item.id,
        l.variant.id,
        ...(l.modifiers.map((m) => m.id).toList()..sort()),
      ].join('|');
      final g = groups[key];
      groups[key] = PrepGroup(g?.sample ?? l, (g?.quantity ?? 0) + l.quantity);
    }
  }
  final list = groups.values.toList();
  final firstSeen = {for (final (i, g) in list.indexed) g: i};
  list.sort((a, b) {
    final byCount = b.quantity.compareTo(a.quantity);
    return byCount != 0 ? byCount : firstSeen[a]!.compareTo(firstSeen[b]!);
  });
  return list;
}
