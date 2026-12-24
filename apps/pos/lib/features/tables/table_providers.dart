import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../data/ids.dart';
import '../../data/providers.dart';
import '../audit/audit.dart';
import '../order_refresh.dart';

/// Every table with who is seated there, for the floor plan.
final tableStatusesProvider = FutureProvider<List<TableStatus>>(
  (ref) => ref.watch(databaseProvider).tableStatuses(),
);

final tableActionsProvider = Provider<TableActions>(TableActions.new);

class TableActions {
  TableActions(this._ref);

  final Ref _ref;

  PosDatabase get _db => _ref.read(databaseProvider);
  DateTime get _now => _ref.read(clockProvider)();

  Future<void> save(CafeTable table) async {
    await _db.saveTable(table);
    await _ref
        .read(auditProvider)
        .record(AuditAction.settingsChanged, 'Floor plan: ${table.name} saved');
    _ref.invalidate(tableStatusesProvider);
  }

  Future<void> remove(CafeTable table) async {
    await _db.removeTable(table.id);
    await _ref
        .read(auditProvider)
        .record(
          AuditAction.settingsChanged,
          'Floor plan: ${table.name} removed',
        );
    _ref.invalidate(tableStatusesProvider);
  }

  Future<void> seat(CafeTable table) async {
    await _db.seat(newId(), table.id, _now);
    _ref.invalidate(tableStatusesProvider);
  }

  Future<void> clear(TableStatus status) async {
    if (!status.settled) {
      throw StateError('${status.unpaid.format()} is still unpaid');
    }
    await _db.endSession(status.session!.id, _now);
    _ref.invalidate(tableStatusesProvider);
  }

  Future<void> move(TableStatus from, CafeTable to) async {
    await _db.moveSession(from.session!.id, to.id);
    refreshAfterOrderChange(_ref);
  }

  /// Combines the table's unpaid orders into the oldest one, one bill.
  /// The others are voided as "Combined into #N".
  Future<Order> combine(List<Order> unpaid) async {
    final sorted = [...unpaid]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    var kept = sorted.first;
    for (final o in sorted.skip(1)) {
      kept = kept.combinedWith(o);
    }
    // Anything not made yet keeps the whole order on the making queue.
    final earliest = sorted
        .map((o) => o.prepStage)
        .reduce((a, b) => a.index <= b.index ? a : b);
    // All of it or none: half a merge would bill the table twice.
    await _db.transaction(() async {
      await _db.saveOrder(kept);
      if (earliest != kept.prepStage) {
        await _db.setPrepStage(kept.id, earliest, _now);
      }
      for (final o in sorted.skip(1)) {
        final reason = 'Combined into #${kept.number}';
        await _db.saveOrder(o.voided(reason));
        await _ref
            .read(auditProvider)
            .record(
              AuditAction.orderVoided,
              'Order #${o.number}: $reason',
              orderId: o.id,
              amount: o.total,
            );
      }
    });
    refreshAfterOrderChange(_ref);
    return kept;
  }
}
