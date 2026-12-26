import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../data/providers.dart';
import '../shell/counter_navigator.dart';
import '../shell/more_screen.dart';
import '../help/help_topics.dart';
import '../register/cart.dart';
import '../register/menu_provider.dart';
import '../staff/staff_providers.dart';
import 'closing_screen.dart';
import 'cash_counter.dart';
import 'day_providers.dart';
import '../../common/problem.dart';
import '../../data/problem_log.dart';

/// Shows [child] (the register) only while today is open. Otherwise it
/// asks for the starting cash, or says the day is closed. It looks at the
/// clock every minute, so a new business day is noticed at the cutoff.
class DayGate extends ConsumerStatefulWidget {
  const DayGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DayGate> createState() => _DayGateState();
}

class _DayGateState extends ConsumerState<DayGate> {
  Timer? _timer;

  /// The day someone chose to open without closing the earlier ones.
  DateTime? _skippedOn;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      final db = ref.read(databaseProvider);
      final time = ref.read(clockProvider)();
      final now = db.businessDay.dateOf(time);
      ref.read(minuteProvider.notifier).tick();
      if (now == ref.read(businessTodayProvider)) return;
      // At the cutoff, let a sale in progress finish first, but not an
      // order forgotten on the register overnight.
      final cart = ref.read(cartProvider);
      final busy = !cart.isEmpty || !isOnTop(context);
      final waited = time.difference(db.businessDay.startOf(now));
      if (busy && waited < const Duration(hours: 1)) return;
      ref.invalidate(businessTodayProvider);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayRowProvider);
    return today.when(
      data: (row) {
        if (row == null) {
          final unclosed = ref.watch(unclosedDaysProvider);
          if (unclosed.isLoading && !unclosed.hasValue) {
            return const Center(child: CircularProgressIndicator());
          }
          final today = ref.watch(businessTodayProvider);
          final days = unclosed.value ?? const [];
          if (days.isNotEmpty && _skippedOn != today) {
            return _UnclosedDay(
              day: days.first,
              onSkip: () => setState(() => _skippedOn = today),
            );
          }
          return const _OpenDay();
        }
        if (row.closedAt != null) return _ClosedDay(row: row);
        return widget.child;
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => LoadProblem(
        'Could not read today.',
        error: e,
        stack: s,
        onRetry: () => ref.invalidate(businessTodayProvider),
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: NahumLook.of(context).counter,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(NahumSpace.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: PaperSlip(
              child: Padding(
                padding: const EdgeInsets.all(NahumSpace.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: NahumSpace.sm),
                    const NahumLogo(height: 72),
                    const SizedBox(height: NahumSpace.lg),
                    ...children,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An earlier day was left open: count and close it before today starts,
/// or carry on and be reminded next time.
class _UnclosedDay extends ConsumerWidget {
  const _UnclosedDay({required this.day, required this.onSkip});

  final DateTime day;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final canClose = ref.watch(currentStaffProvider)?.role.canCloseDay ?? false;
    return _Centered(
      children: [
        Text(
          '${formatDay(day)} was not closed',
          style: text.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: NahumSpace.sm),
        Text(
          canClose
              ? 'Count the drawer and close it now, before any of today\'s '
                    'cash goes in.'
              : 'Ask the owner or a manager to close it. You can open today '
                    'in the meantime, but count the drawer first.',
          style: text.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: NahumSpace.lg),
        if (canClose) ...[
          FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => ClosingScreen(day: day)),
            ),
            child: Text('Close ${formatDay(day)}'),
          ),
          const SizedBox(height: NahumSpace.sm),
          TextButton(onPressed: onSkip, child: const Text('Do it later')),
        ] else
          OutlinedButton(
            onPressed: onSkip,
            child: const Text('Open today first'),
          ),
      ],
    );
  }
}

String _greeting(DateTime now) => switch (now.hour) {
  >= 5 && < 12 => 'Good morning!',
  >= 12 && < 18 => 'Good afternoon!',
  _ => 'Good evening!',
};

class _OpenDay extends ConsumerStatefulWidget {
  const _OpenDay();

  @override
  ConsumerState<_OpenDay> createState() => _OpenDayState();
}

class _OpenDayState extends ConsumerState<_OpenDay> {
  final _float = TextEditingController();
  bool _prefilled = false;
  bool _saving = false;

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  Money? get _money {
    final pesos = double.tryParse(_float.text);
    if (pesos == null || pesos < 0) return null;
    return Money((pesos * 100).round());
  }

  Future<void> _countPieces() async {
    final pieces = await countPieces(context);
    if (pieces == null || !mounted) return;
    setState(
      () =>
          _float.text = (piecesTotal(pieces).centavos / 100).toStringAsFixed(2),
    );
  }

  Future<void> _open() async {
    final float = _money;
    if (float == null || _saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(dayActionsProvider).open(float);
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('The day was not opened. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final last = ref.watch(lastFloatProvider).value;
    if (!_prefilled && last != null) {
      _prefilled = true;
      _float.text = (last.centavos / 100).toStringAsFixed(
        last.centavos % 100 == 0 ? 0 : 2,
      );
    }
    final today = ref.watch(businessTodayProvider);

    return _Centered(
      children: [
        Text(
          _greeting(ref.watch(clockProvider)()),
          style: text.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: NahumSpace.sm),
        Text(
          'Count the cash in the drawer to open ${formatDay(today)}.',
          style: text.bodyLarge,
          textAlign: TextAlign.center,
        ),
        if (ref.watch(clockWarningProvider).value case final warning?) ...[
          const SizedBox(height: NahumSpace.md),
          Text(
            warning,
            style: text.bodyLarge!.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: NahumSpace.lg),
        TextField(
          controller: _float,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          style: text.headlineSmall!.tabular,
          decoration: InputDecoration(
            labelText: 'Starting cash',
            prefixText: '₱ ',
            helperText: last == null
                ? null
                : 'Last time you started with ${last.format()}.',
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _open(),
        ),
        const SizedBox(height: NahumSpace.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _countPieces,
            icon: const Icon(Icons.payments_outlined),
            label: const Text('Count bills and coins'),
          ),
        ),
        const SizedBox(height: NahumSpace.lg),
        FilledButton(
          onPressed: _money == null || _saving ? null : _open,
          child: const Text('Open the day'),
        ),
        const SizedBox(height: NahumSpace.lg),
        Text(
          'Tip: ${tipFor(today)}',
          style: text.bodyMedium!.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ClosedDay extends ConsumerWidget {
  const _ClosedDay({required this.row});

  final BusinessDayRow row;

  Future<void> _reopen(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reopen today?'),
        content: const Text(
          'Use this if more customers came in after closing. '
          'You will count the cash again when you close.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reopen'),
          ),
        ],
      ),
    );
    if (ok ?? false) await ref.read(dayActionsProvider).reopen();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final closedAt = row.closedAt!;
    final canManage =
        ref.watch(currentStaffProvider)?.role.canCloseDay ?? false;
    return _Centered(
      children: [
        Text(
          'Today is closed',
          style: text.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: NahumSpace.sm),
        Text(
          'Closed at ${formatTime(closedAt)} with '
          '${Money(row.countedCash ?? 0).format()} counted. '
          'The next day opens after 5 AM.',
          style: text.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: NahumSpace.lg),
        // Reports and backups for the owner, clocking out for everyone.
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const MoreScreen(dayClosed: true),
            ),
          ),
          icon: const Icon(Icons.menu),
          label: const Text('Open the menu'),
        ),
        const SizedBox(height: NahumSpace.sm),
        if (canManage) ...[
          TextButton(
            onPressed: () => _reopen(context, ref),
            child: const Text('Reopen the day'),
          ),
        ] else
          Text(
            'Ask the owner or a manager if the day needs reopening.',
            style: text.bodyMedium,
            textAlign: TextAlign.center,
          ),
        const SizedBox(height: NahumSpace.sm),
        TextButton(
          onPressed: ref.read(currentStaffProvider.notifier).lock,
          child: const Text('Lock'),
        ),
      ],
    );
  }
}
