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

/// Today's money, whatever day the Money screen is showing.
final todayMoneyProvider = FutureProvider<MoneySummary>(
  (ref) => ref
      .watch(databaseProvider)
      .moneySummary(ref.watch(businessTodayProvider)),
);

final lastFloatProvider = FutureProvider<Money?>(
  (ref) => ref.watch(databaseProvider).lastFloat(),
);

final uncheckedPaymentsProvider = FutureProvider<List<UncheckedPayment>>(
  (ref) => ref
      .watch(databaseProvider)
      .uncheckedPayments(ref.watch(businessTodayProvider)),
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
    await _ref.read(menuEditorProvider).clearSoldOut();
    _refresh();
  }

  Future<void> close({required Money counted, String? note}) async {
    final expected = (await _db.moneySummary(_today)).cash.expected;
    await _db.closeDay(
      _today,
      counted: counted,
      note: note,
      at: _ref.read(clockProvider)(),
    );
    // A copy of the day's records stays on the device.
    await _ref.read(backupServiceProvider).saveAutomatic();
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
            'Counted ${counted.format()}. $result',
            if (note != null && note.trim().isNotEmpty) note.trim(),
          ].join('. '),
          amount: counted,
        );
    _refresh();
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
    _ref.invalidate(todayMoneyProvider);
  }

  void _refresh() {
    _ref.invalidate(todayRowProvider);
    _ref.invalidate(lastFloatProvider);
    _ref.invalidate(moneySummaryProvider);
    _ref.invalidate(todayMoneyProvider);
  }
}
