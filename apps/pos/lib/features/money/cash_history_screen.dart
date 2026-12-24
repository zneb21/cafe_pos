import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../common/problem.dart';
import '../../data/providers.dart';

final cashCountsProvider = FutureProvider.autoDispose<List<CashCount>>(
  (ref) => ref.watch(databaseProvider).cashCounts(),
);

/// How the drawer came out on the last closed days, to notice a pattern
/// rather than one bad night.
class CashHistoryScreen extends ConsumerWidget {
  const CashHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(cashCountsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Over and short')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: counts.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => LoadProblem(
              'Could not add up the counts.',
              error: e,
              stack: s,
              onRetry: () => ref.invalidate(cashCountsProvider),
            ),
            data: (list) => list.isEmpty
                ? const EmptyNote(
                    title: 'No closed days yet',
                    body: 'Each closing count shows here.',
                  )
                : _List(list),
          ),
        ),
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List(this.counts);

  final List<CashCount> counts;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final total = Money.sum(counts.map((c) => c.difference));
    final right = counts.where((c) => c.difference.isZero).length;
    String words(Money m) => m.isZero
        ? 'Exactly right'
        : m.isNegative
        ? 'Short ${(-m).format()}'
        : 'Over ${m.format()}';
    return ListView(
      padding: const EdgeInsets.all(NahumSpace.md),
      children: [
        Text(
          counts.length == 1
              ? 'The last closed day'
              : 'The last ${counts.length} closed days',
          style: text.titleMedium,
        ),
        const SizedBox(height: NahumSpace.xs),
        Text(words(total), style: text.headlineMedium!.tabular),
        Text(
          'in all. $right of ${counts.length} exactly right.',
          style: text.bodyLarge,
        ),
        const SizedBox(height: NahumSpace.md),
        for (final c in counts)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(formatDay(c.day)),
            subtitle: Text(
              [
                'Counted ${c.counted.format()} of ${c.expected.format()}',
                if (c.note != null && c.note!.isNotEmpty) c.note!,
              ].join('\n'),
            ),
            trailing: Text(
              words(c.difference),
              style: text.titleSmall!.tabular.copyWith(
                color: c.difference.isNegative ? scheme.error : null,
              ),
            ),
          ),
      ],
    );
  }
}
