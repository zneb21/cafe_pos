import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../common/day_choice.dart';
import '../../data/providers.dart';
import '../staff/staff_providers.dart';
import '../../data/problem_log.dart';

final auditProvider = Provider<Audit>(Audit.new);

/// Writes sensitive actions to the activity log, stamped with the time
/// and whoever is signed in.
class Audit {
  Audit(this._ref);

  final Ref _ref;

  /// Never stops the action it records: a failed log write is reported
  /// in debug output only.
  Future<void> record(
    AuditAction action,
    String detail, {
    String? orderId,
    Money? amount,
  }) async {
    try {
      await _ref
          .read(databaseProvider)
          .addAudit(
            AuditEntry(
              at: _ref.read(clockProvider)(),
              action: action,
              detail: detail,
              staffId: _ref.read(currentStaffProvider)?.id,
              orderId: orderId,
              amount: amount,
            ),
          );
      _ref.invalidate(activityLogProvider);
    } catch (e, s) {
      ProblemLog.add(e, s);
    }
  }
}

final activityDayProvider = NotifierProvider<DayChoice, DateTime>(
  DayChoice.new,
);

final activityLogProvider = FutureProvider<List<AuditEntry>>(
  (ref) =>
      ref.watch(databaseProvider).auditLogOn(ref.watch(activityDayProvider)),
);
