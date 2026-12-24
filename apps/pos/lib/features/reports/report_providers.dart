import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../data/providers.dart';

enum ReportPreset {
  today('Today'),
  yesterday('Yesterday'),
  week('Last 7 days'),
  month('This month'),
  lastMonth('Last month'),
  custom('Pick dates');

  const ReportPreset(this.label);
  final String label;
}

typedef ReportRange = ({ReportPreset preset, DateTime from, DateTime to});

/// The business days the Reports screen covers, first to last.
final reportRangeProvider = NotifierProvider<ReportRangeChoice, ReportRange>(
  ReportRangeChoice.new,
);

class ReportRangeChoice extends Notifier<ReportRange> {
  DateTime get _today =>
      ref.read(databaseProvider).businessDay.dateOf(ref.read(clockProvider)());

  @override
  ReportRange build() => _for(ReportPreset.today);

  ReportRange _for(ReportPreset p) {
    final t = _today;
    DateTime d(int y, int m, int day) => DateTime(y, m, day);
    return switch (p) {
      ReportPreset.today => (preset: p, from: t, to: t),
      ReportPreset.yesterday => (
        preset: p,
        from: d(t.year, t.month, t.day - 1),
        to: d(t.year, t.month, t.day - 1),
      ),
      ReportPreset.week => (
        preset: p,
        from: d(t.year, t.month, t.day - 6),
        to: t,
      ),
      ReportPreset.month => (preset: p, from: d(t.year, t.month, 1), to: t),
      ReportPreset.lastMonth => (
        preset: p,
        from: d(t.year, t.month - 1, 1),
        to: d(t.year, t.month, 0),
      ),
      ReportPreset.custom => state,
    };
  }

  void choose(ReportPreset p) => state = _for(p);

  void custom(DateTime from, DateTime to) => state = (
    preset: ReportPreset.custom,
    from: DateTime(from.year, from.month, from.day),
    to: DateTime(to.year, to.month, to.day),
  );
}

final reportProvider = FutureProvider<SalesReport>((ref) {
  final r = ref.watch(reportRangeProvider);
  return ref.watch(databaseProvider).report(r.from, r.to);
});
