import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../common/range_bar.dart';
import '../../data/providers.dart';
import '../day/day_providers.dart';

/// The business days the Reports screen covers, first to last.
final reportRangeProvider = NotifierProvider<ReportRangeChoice, ReportRange>(
  ReportRangeChoice.new,
);

/// The days insights look at, and the same number of days before them.
/// Today is left out while it is still going: half a day would look like a
/// bad one.
typedef Comparison = ({
  DateTime from,
  DateTime to,
  DateTime was,
  DateTime until,
});

Comparison? comparisonFor(DateTime from, DateTime to, DateTime today) {
  final last = to.isBefore(today)
      ? to
      : DateTime(today.year, today.month, today.day - 1);
  if (last.isBefore(from)) return null;
  // Counted in UTC, where every day is 24 hours.
  DateTime utc(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  final days = utc(last).difference(utc(from)).inDays + 1;
  return (
    from: from,
    to: last,
    was: DateTime(from.year, from.month, from.day - days),
    until: DateTime(from.year, from.month, from.day - 1),
  );
}

/// What stands out in the chosen days. Empty when there is too little.
final insightsProvider =
    FutureProvider<({Comparison dates, List<Insight> found})?>((ref) async {
      final r = ref.watch(reportRangeProvider);
      final dates = comparisonFor(
        r.from,
        r.to,
        ref.watch(businessTodayProvider),
      );
      if (dates == null) return null;
      final db = ref.watch(databaseProvider);
      final now = await db.report(dates.from, dates.to);
      if (now.byDay.length < 7) return null;
      final before = await db.report(dates.was, dates.until);
      return (dates: dates, found: insightsFor(now, before));
    });

final reportProvider = FutureProvider<SalesReport>((ref) {
  final r = ref.watch(reportRangeProvider);
  return ref.watch(databaseProvider).report(r.from, r.to);
});
