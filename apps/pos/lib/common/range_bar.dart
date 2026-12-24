import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../data/providers.dart';
import 'format.dart';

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

/// Today, Last 7 days, This month... and the dates that means.
class RangeBar extends ConsumerWidget {
  const RangeBar({
    super.key,
    required this.provider,
    this.inset = NahumSpace.md,
  });

  /// Space at the sides, when the page around it has none.
  final double inset;

  final NotifierProvider<ReportRangeChoice, ReportRange> provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = ref.watch(provider);
    final choice = ref.read(provider.notifier);
    final text = Theme.of(context).textTheme;
    final single = range.from == range.to;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset, vertical: NahumSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final p in ReportPreset.values)
                  Padding(
                    padding: const EdgeInsets.only(right: NahumSpace.sm),
                    child: ChoiceChip(
                      label: Text(p.label),
                      selected: range.preset == p,
                      showCheckmark: false,
                      onSelected: (_) async {
                        if (p != ReportPreset.custom) return choice.choose(p);
                        final today = choice.build().to;
                        final picked = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2024),
                          lastDate: today,
                          initialDateRange: DateTimeRange(
                            start: range.from,
                            end: range.to,
                          ),
                        );
                        if (picked != null) {
                          choice.custom(picked.start, picked.end);
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: NahumSpace.xs),
          Text(
            single
                ? formatDay(range.from)
                : '${formatDay(range.from)} to ${formatDay(range.to)}',
            style: text.titleMedium,
          ),
        ],
      ),
    );
  }
}
