import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../common/format.dart';
import '../../data/providers.dart';
import '../audit/audit.dart';
import '../backup/backup_service.dart';
import '../money/money_providers.dart';
import '../register/menu_provider.dart';

/// Today's business day (sales before the 5 AM cutoff belong to the day
/// before).
final businessTodayProvider = Provider<DateTime>(
  (ref) => ref
      .watch(databaseProvider)
      .businessDay
      .dateOf(ref.watch(clockProvider)()),
);

/// Today's row: null until the day is opened.
final todayRowProvider = FutureProvider<BusinessDayRow?>(
  (ref) => ref.watch(databaseProvider).day(ref.watch(businessTodayProvider)),
);

/// The money of the day being closed, whatever the Money screen shows.
final dayMoneyProvider = FutureProvider.family<MoneySummary, DateTime>(
  (ref, day) => ref.watch(databaseProvider).moneySummary(day),
);

/// Earlier days that were opened but never closed, oldest first.
final unclosedDaysProvider = FutureProvider<List<DateTime>>(
  (ref) => ref
      .watch(databaseProvider)
      .unclosedDaysBefore(ref.watch(businessTodayProvider)),
);

/// What looks wrong with the device's clock, or null when it looks fine.
final clockWarningProvider = FutureProvider<String?>((ref) async {
  final now = ref.watch(clockProvider)();
  final last = await ref.watch(databaseProvider).lastActivity();
  if (last == null) return null;
  if (last.difference(now) > const Duration(minutes: 5)) {
    return 'This device says it is ${formatDay(now)}, ${formatTime(now)}, '
        'but the register was last used ${formatDay(last)}, '
        '${formatTime(last)}. Check the date and time before opening.';
  }
  final days = now.difference(last).inDays;
  if (days >= 30) {
    return 'The register was last used $days days ago, on '
        '${formatDay(last)}, ${last.year}. If that is not right, check the '
        'date on this device.';
  }
  return null;
});

final lastFloatProvider = FutureProvider<Money?>(
  (ref) => ref.watch(databaseProvider).lastFloat(),
);

final uncheckedPaymentsProvider =
    FutureProvider.family<List<UncheckedPayment>, DateTime>(
      (ref, day) => ref.watch(databaseProvider).uncheckedPayments(day),
    );

/// Opening, closing and reopening today.
final dayActionsProvider = Provider<DayActions>(DayActions.new);

class DayActions {
  DayActions(this._ref);

  final Ref _ref;

  PosDatabase get _db => _ref.read(databaseProvider);
  DateTime get _today => _ref.read(businessTodayProvider);

  Future<void> open(Money float) async {
    await _db.openDay(_today, float, at: _ref.read(clockProvider)());
    await _ref.read(menuEditorProvider).startDay(_today);
    _refresh();
  }

  /// Closes [day] (today when null) and returns whether the automatic
  /// backup was saved.
  Future<bool> close({
    required Money counted,
    String? note,
    DateTime? day,
  }) async {
    final date = day ?? _today;
    final expected = (await _db.moneySummary(date)).cash.expected;
    await _db.closeDay(
      date,
      counted: counted,
      note: note,
      at: _ref.read(clockProvider)(),
    );
    final diff = counted - expected;
    final result = diff.isZero
        ? 'Exactly right'
        : diff.isNegative
        ? 'Short by ${(expected - counted).format()}'
        : 'Over by ${diff.format()}';
    await _ref
        .read(auditProvider)
        .record(
          AuditAction.dayClosed,
          [
            if (date != _today) formatDay(date),
            'Counted ${counted.format()}. $result',
            if (note != null && note.trim().isNotEmpty) note.trim(),
          ].join('. '),
          amount: counted,
        );
    // A copy of the day's records, this entry included, stays on the device.
    await _ref.read(backupServiceProvider).saveAutomatic();
    _refresh();
    final status = await _ref.read(backupStatusProvider.future);
    return status.error == null;
  }

  Future<void> reopen() async {
    await _db.reopenDay(_today);
    await _ref
        .read(auditProvider)
        .record(AuditAction.dayReopened, 'Reopened ${formatDay(_today)}');
    _refresh();
  }

  Future<void> markChecked(String paymentId) async {
    await _db.markPaymentVerified(paymentId);
    _ref.invalidate(uncheckedPaymentsProvider);
    _ref.invalidate(moneySummaryProvider);
    _ref.invalidate(dayMoneyProvider);
  }

  void _refresh() {
    _ref.invalidate(todayRowProvider);
    _ref.invalidate(lastFloatProvider);
    _ref.invalidate(moneySummaryProvider);
    _ref.invalidate(dayMoneyProvider);
    _ref.invalidate(unclosedDaysProvider);
  }
}
