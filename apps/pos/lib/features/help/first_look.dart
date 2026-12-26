import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/problem_log.dart';
import '../../data/providers.dart';
import '../practice/practice.dart';
import '../shell/counter_navigator.dart';
import '../staff/staff_providers.dart';
import 'help_screen.dart';

String _seenKey(String staffId) => 'tour.$staffId';

const _pages = [
  (
    Icons.touch_app_outlined,
    'Tap a price',
    'It goes on the order at once. Tap the name instead to choose '
        'sweetness, ice and add-ons.',
  ),
  (
    Icons.receipt_long_outlined,
    'Check the slip',
    'The order is on the paper slip. Tap a line to change it, or swipe it '
        'away.',
  ),
  (
    Icons.payments_outlined,
    'Take the money',
    'Tap *Pay* and choose how. Use *Pay later* for a table that is still '
        'eating.',
  ),
  (
    Icons.apps,
    'Everything else',
    'The bar is on every screen: the queue, unpaid orders, tables. *More* '
        'has the rest, closing the day, and *Help* with short answers.',
  ),
];

/// Shows the tour once to each person, the first time they get to the
/// register.
class FirstLook extends ConsumerStatefulWidget {
  const FirstLook({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<FirstLook> createState() => _FirstLookState();
}

class _FirstLookState extends ConsumerState<FirstLook> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybe());
  }

  Future<void> _maybe() async {
    if (!mounted) return;
    final me = ref.read(currentStaffProvider);
    if (me == null || ref.read(practiceProvider).isOn) return;
    final db = ref.read(databaseProvider);
    try {
      if (await db.state(_seenKey(me.id)) != null) return;
      // Written first: a tour cut short is not shown again.
      await db.setState(_seenKey(me.id), 'seen');
    } catch (e, s) {
      ProblemLog.add(e, s);
      return;
    }
    if (mounted && isOnTop(context)) {
      await showFirstLook(context);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

Future<void> showFirstLook(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const _Tour());

class _Tour extends ConsumerStatefulWidget {
  const _Tour();

  @override
  ConsumerState<_Tour> createState() => _TourState();
}

class _TourState extends ConsumerState<_Tour> {
  int _at = 0;

  Future<void> _practise() async {
    final me = ref.read(currentStaffProvider);
    final start = ref.read(practiceProvider).start;
    Navigator.pop(context);
    try {
      if (me != null) await start?.call(me);
    } catch (e, s) {
      ProblemLog.add(e, s);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final (icon, title, words) = _pages[_at];
    final last = _at == _pages.length - 1;
    final canPractise = ref.watch(practiceProvider).start != null;
    return AlertDialog(
      icon: Icon(icon, size: 40, color: scheme.primary),
      title: Text(title, textAlign: TextAlign.center),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HelpWords(words),
              const SizedBox(height: NahumSpace.md),
              Text(
                '${_at + 1} of ${_pages.length}',
                style: text.bodyMedium!.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (!last)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Skip'),
          )
        else if (canPractise)
          TextButton(onPressed: _practise, child: const Text('Practise first')),
        FilledButton(
          onPressed: last
              ? () => Navigator.pop(context)
              : () => setState(() => _at++),
          child: Text(last ? 'Start' : 'Next'),
        ),
      ],
    );
  }
}
