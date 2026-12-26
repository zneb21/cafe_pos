import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/day_choice.dart';
import '../../common/format.dart';
import '../../common/problem.dart';
import '../../data/problem_log.dart';
import '../../data/providers.dart';
import '../reports/summary_pdf.dart';

final storyDayProvider = NotifierProvider<DayChoice, DateTime>(DayChoice.new);

typedef _Told = ({SalesReport report, Story story, int drinks});

/// A day, or the month holding it, told as a few facts.
final storyProvider =
    FutureProvider.family<_Told, ({DateTime day, bool month})>((ref, of) async {
      final db = ref.watch(databaseProvider);
      final d = of.day;
      if (of.month) {
        final first = DateTime(d.year, d.month);
        final report = await db.report(first, DateTime(d.year, d.month + 1, 0));
        final before = await db.report(
          DateTime(d.year, d.month - 1),
          DateTime(d.year, d.month, 0),
        );
        return (
          report: report,
          story: Story.ofMonth(report, before),
          drinks: report.barItems,
        );
      }
      final report = await db.report(d, d);
      final earlier = [
        for (var week = 1; week <= 4; week++)
          await db.report(
            DateTime(d.year, d.month, d.day - 7 * week),
            DateTime(d.year, d.month, d.day - 7 * week),
          ),
      ];
      return (
        report: report,
        story: Story.ofDay(
          report,
          await db.ordersOn(d),
          earlier: [
            for (final r in earlier)
              if (r.orderCount > 0) r.sales,
          ],
        ),
        drinks: report.barItems,
      );
    });

/// "Today at Nahum": the day on one slip of paper, something to read
/// together after closing.
class StoryScreen extends ConsumerStatefulWidget {
  const StoryScreen({super.key});

  @override
  ConsumerState<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends ConsumerState<StoryScreen> {
  bool _month = false;

  Future<void> _save(DateTime day) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final today = ref.read(storyDayProvider.notifier).today();
      final last = DateTime(day.year, day.month + 1, 0);
      final saved = await saveSummaryPdf(
        ref,
        _month ? DateTime(day.year, day.month) : day,
        _month ? (last.isAfter(today) ? today : last) : day,
      );
      if (saved) {
        messenger.showSnackBar(const SnackBar(content: Text('Saved.')));
      }
    } catch (e, s) {
      ProblemLog.add(e, s);
      messenger.showSnackBar(
        const SnackBar(content: Text('Not saved. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final day = ref.watch(storyDayProvider);
    final choice = ref.read(storyDayProvider.notifier);
    final key = (day: day, month: _month);
    final told = ref.watch(storyProvider(key));
    final today = choice.today();
    final thisMonth = day.year == today.year && day.month == today.month;
    return NahumPage(
      appBar: AppBar(
        title: const Text('Story'),
        actions: [
          BarAction(
            onPressed: () => _save(day),
            icon: Icons.picture_as_pdf_outlined,
            label: 'Save the summary',
          ),
          const SizedBox(width: NahumSpace.sm),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(NahumSpace.md),
            children: [
              Center(
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Day')),
                    ButtonSegment(value: true, label: Text('Month')),
                  ],
                  selected: {_month},
                  showSelectedIcon: false,
                  onSelectionChanged: (v) => setState(() => _month = v.first),
                ),
              ),
              const SizedBox(height: NahumSpace.sm),
              if (_month)
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Month before',
                      onPressed: () =>
                          choice.set(DateTime(day.year, day.month, 0)),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        formatMonth(day),
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next month',
                      onPressed: thisMonth
                          ? null
                          : () {
                              final last = DateTime(day.year, day.month + 2, 0);
                              choice.set(last.isAfter(today) ? today : last);
                            },
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                )
              else
                DayPickerBar(provider: storyDayProvider),
              const SizedBox(height: NahumSpace.md),
              told.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(NahumSpace.xl),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, s) => LoadProblem(
                  'Could not read these days.',
                  error: e,
                  stack: s,
                  onRetry: () => ref.invalidate(storyProvider(key)),
                ),
                data: (t) => _Page(
                  told: t,
                  title: _month
                      ? '${formatMonth(day).split(' ').first} at Nahum'
                      : day == today
                      ? 'Today at Nahum'
                      : '${weekdayNames[day.weekday - 1]} at Nahum',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.told, required this.title});

  final _Told told;
  final String title;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final r = told.report;
    return PaperSlip(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          NahumSpace.lg,
          NahumSpace.xl,
          NahumSpace.lg,
          NahumSpace.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              // Already a headline; any larger and "Wednesday" breaks.
              textScaler: MediaQuery.textScalerOf(
                context,
              ).clamp(maxScaleFactor: 1.3),
              style: TextStyle(
                fontFamily: 'packages/${NahumFonts.package}/${NahumFonts.hand}',
                fontSize: 30,
                height: 1.2,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: NahumSpace.md),
            if (r.orderCount == 0)
              Text('Nothing sold yet.', style: text.bodyLarge)
            else ...[
              Wrap(
                spacing: NahumSpace.xl,
                runSpacing: NahumSpace.md,
                children: [
                  _Figure(r.sales.format(), 'in sales'),
                  _Figure(
                    '${r.orderCount}',
                    r.orderCount == 1 ? 'order' : 'orders',
                  ),
                  if (told.drinks > 0)
                    _Figure(
                      '${told.drinks}',
                      told.drinks == 1 ? 'drink made' : 'drinks made',
                    ),
                ],
              ),
              const SizedBox(height: NahumSpace.md),
              const DottedRule(),
              const SizedBox(height: NahumSpace.md),
              for (final i in told.story.lines) InsightLine(i),
            ],
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.number, this.label);

  final String number;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(number, style: text.headlineLarge!.tabular),
          ),
          Text(label, style: text.bodyMedium),
        ],
      ),
    );
  }
}

/// A sentence, and under it the numbers it came from.
class InsightLine extends StatelessWidget {
  const InsightLine(this.insight, {super.key});

  final Insight insight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: NahumSpace.md),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(insight.text, style: theme.textTheme.titleMedium),
            Text(
              insight.basis,
              style: theme.textTheme.bodyMedium!.tabular.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
