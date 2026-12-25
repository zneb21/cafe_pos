import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/problem_log.dart';
import '../practice/practice.dart';
import '../staff/staff_providers.dart';
import '../customers/settle.dart';
import 'first_look.dart';
import 'help_topics.dart';

/// Short answers that work without the internet, and a way to practise.
class HelpScreen extends ConsumerStatefulWidget {
  const HelpScreen({super.key});

  @override
  ConsumerState<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends ConsumerState<HelpScreen> {
  String _query = '';

  static bool _matches(HelpTopic t, String query) {
    final all = '${t.title} ${t.also} ${t.steps.join(' ')}'.toLowerCase();
    return query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .every(all.contains);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final searching = _query.trim().isNotEmpty;
    final found = {
      for (final MapEntry(:key, :value) in helpTopics.entries)
        key: [
          for (final t in value)
            if (_matches(t, _query)) t,
        ],
    }..removeWhere((_, topics) => topics.isEmpty);
    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(NahumSpace.md),
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: 'What do you want to do?',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              if (!searching) ...[
                const SizedBox(height: NahumSpace.md),
                const _PracticeCard(),
              ],
              if (found.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: NahumSpace.xl),
                  child: EmptyNote(
                    title: 'Nothing about that yet',
                    body: 'Try another word, like cash, table or refund.',
                  ),
                ),
              for (final MapEntry(:key, :value) in found.entries) ...[
                const SizedBox(height: NahumSpace.lg),
                Text(key, style: text.titleLarge),
                for (final t in value) _Topic(t, key: ValueKey(t.title)),
              ],
              const SizedBox(height: NahumSpace.xl),
            ],
          ),
        ),
      ),
    );
  }
}

class _PracticeCard extends ConsumerWidget {
  const _PracticeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final me = ref.watch(currentStaffProvider);
    final start = ref.watch(practiceProvider).start;
    return Container(
      padding: const EdgeInsets.all(NahumSpace.md),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.all(NahumRadius.card),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('New here?', style: text.titleLarge),
          const SizedBox(height: NahumSpace.xs),
          Text(
            start == null
                ? 'You are practising now. Try anything: nothing is saved.'
                : 'Practise on a copy of the menu with made-up orders. '
                      'Real sales are not touched, and it is all gone when '
                      'you stop.',
            style: text.bodyLarge,
          ),
          const SizedBox(height: NahumSpace.sm),
          Wrap(
            spacing: NahumSpace.sm,
            runSpacing: NahumSpace.sm,
            children: [
              if (start != null && me != null)
                FilledButton.icon(
                  onPressed: () async {
                    try {
                      await start(me);
                    } catch (e, s) {
                      ProblemLog.add(e, s);
                      if (context.mounted) {
                        tryAgain(context, 'Practice could not start');
                      }
                    }
                  },
                  icon: const Icon(Icons.school_outlined),
                  label: const Text('Practise'),
                ),
              OutlinedButton(
                onPressed: () => showFirstLook(context),
                child: const Text('Take the short tour'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Topic extends StatelessWidget {
  const _Topic(this.topic, {super.key});

  final HelpTopic topic;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ExpansionTile(
      title: Text(topic.title, style: text.titleMedium),
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: NahumSpace.md),
      shape: const Border(),
      children: [
        for (final (i, step) in topic.steps.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: NahumSpace.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (topic.steps.length > 1)
                  SizedBox(
                    width: MediaQuery.textScalerOf(context).scale(28),
                    child: Text('${i + 1}.', style: text.titleMedium),
                  ),
                Expanded(child: HelpWords(step)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Words with the *names of buttons* standing out.
class HelpWords extends StatelessWidget {
  const HelpWords(this.words, {super.key});

  final String words;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge!;
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, part) in words.split('*').indexed)
            TextSpan(
              text: part,
              style: i.isOdd
                  ? const TextStyle(fontWeight: FontWeight.w700)
                  : null,
            ),
        ],
      ),
      style: style,
    );
  }
}
