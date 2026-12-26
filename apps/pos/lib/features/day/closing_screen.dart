import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../data/providers.dart';
import '../backup/backup_screen.dart';
import '../backup/backup_service.dart';
import '../practice/practice.dart';
import '../register/checkout.dart';
import '../shell/counter_navigator.dart';
import '../staff/staff_providers.dart';
import '../unpaid/unpaid_screen.dart';
import 'cash_counter.dart';
import 'day_providers.dart';
import '../story/story_screen.dart';
import '../../data/problem_log.dart';

/// Closing the day, one calm step at a time: open tabs, online payments,
/// a blind cash count, then the result.
class ClosingScreen extends ConsumerStatefulWidget {
  const ClosingScreen({super.key, this.day});

  /// An earlier day that was never closed; null closes today.
  final DateTime? day;

  @override
  ConsumerState<ClosingScreen> createState() => _ClosingScreenState();
}

enum _Step { unpaid, online, count, result, done }

class _ClosingScreenState extends ConsumerState<ClosingScreen> {
  _Step _step = _Step.unpaid;
  bool _keepUnpaid = false;
  bool _backedUp = true;
  late final DateTime _day = widget.day ?? ref.read(businessTodayProvider);
  final _counted = TextEditingController();
  final _note = TextEditingController();
  bool _saving = false;

  /// Each bill and coin, if they were counted that way.
  Map<Money, int> _pieces = const {};

  @override
  void initState() {
    super.initState();
    // Start from what is saved right now, once the first frame is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.invalidate(unpaidOrdersProvider);
      ref.invalidate(uncheckedPaymentsProvider);
      ref.invalidate(dayMoneyProvider);
    });
  }

  @override
  void dispose() {
    _counted.dispose();
    _note.dispose();
    super.dispose();
  }

  Money? get _countedMoney {
    final pesos = double.tryParse(_counted.text);
    if (pesos == null || pesos < 0) return null;
    return Money((pesos * 100).round());
  }

  Future<void> _countPieces() async {
    final pieces = await countPieces(context, start: _pieces);
    if (pieces == null || !mounted) return;
    setState(() {
      _pieces = pieces;
      _counted.text = (piecesTotal(pieces).centavos / 100).toStringAsFixed(2);
    });
  }

  /// What to put away so tomorrow starts with [float], in actual bills when
  /// they were counted.
  String _putAway(Money counted, Money float) {
    final safe = piecesForSafe(_pieces, float);
    if (safe.isEmpty) {
      return 'Leave ${float.format()} for tomorrow and put '
          '${(counted - float).format()} in the safe.';
    }
    final away = piecesTotal(safe);
    return 'Put ${away.format()} in the safe: ${piecesWords(safe)}. '
        'That leaves ${(counted - away).format()} for tomorrow, with the '
        'small bills and coins for change.';
  }

  void _go(_Step step) => setState(() => _step = step);

  Future<void> _close() async {
    setState(() => _saving = true);
    try {
      final note = _note.text.trim();
      _backedUp = await ref
          .read(dayActionsProvider)
          .close(
            day: _day,
            counted: _countedMoney!,
            note: note.isEmpty ? null : note,
          );
      _go(_Step.done);
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('The day was not closed. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stepNumber = _step.index + 1;
    return NahumPage(
      appBar: AppBar(
        title: Text(
          _step == _Step.done
              ? 'Day closed'
              : widget.day == null
              ? 'Close the day  ·  $stepNumber of 4'
              : 'Close ${formatDay(_day)}  ·  $stepNumber of 4',
        ),
        automaticallyImplyLeading: _step != _Step.done,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(NahumSpace.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: PaperCard(
              padding: const EdgeInsets.all(NahumSpace.lg),
              child: switch (_step) {
                _Step.unpaid => _unpaidStep(context),
                _Step.online => _onlineStep(context),
                _Step.count => _countStep(context),
                _Step.result => _resultStep(context),
                _Step.done => _doneStep(context),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _layout({
    required String title,
    required String intro,
    required List<Widget> children,
    required Widget action,
    VoidCallback? onBack,
  }) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: text.headlineMedium),
        const SizedBox(height: NahumSpace.sm),
        Text(intro, style: text.bodyLarge),
        const SizedBox(height: NahumSpace.lg),
        ...children,
        const SizedBox(height: NahumSpace.lg),
        action,
        if (onBack != null) ...[
          const SizedBox(height: NahumSpace.sm),
          TextButton(onPressed: onBack, child: const Text('Back')),
        ],
      ],
    );
  }

  Widget _unpaidStep(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final all = ref.watch(unpaidOrdersProvider).value ?? const <Order>[];
    // Accounts are meant to stay open; only tabs need a decision tonight.
    final orders = [
      for (final o in all)
        if (o.payLater != PayLater.account) o,
    ];
    final onAccounts =
        Money.sum(all.map((o) => o.balance)) -
        Money.sum(orders.map((o) => o.balance));
    final owed = Money.sum(orders.map((o) => o.balance));
    final needsDecision = orders.isNotEmpty && !_keepUnpaid;

    return _layout(
      title: 'Open tabs',
      intro: orders.isEmpty
          ? onAccounts > Money.zero
                ? 'No open tabs. Nice.'
                : 'Everyone has paid. Nice.'
          : '${orders.length == 1 ? '1 order is' : '${orders.length} orders are'}'
                ' still unpaid, ${owed.format()} in all. Collect them now, '
                'or keep them as unpaid.',
      children: [
        if (onAccounts > Money.zero)
          Padding(
            padding: const EdgeInsets.only(bottom: NahumSpace.md),
            child: Text(
              '${onAccounts.format()} more is on customer accounts, to be '
              'paid another day.',
              style: text.bodyMedium,
            ),
          ),
        if (orders.isNotEmpty) ...[
          for (final o in orders.take(5))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: NahumSpace.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${o.customerName}  ·  Order #${o.number}',
                      style: text.bodyLarge,
                    ),
                  ),
                  Text(o.balance.format(), style: text.bodyLarge!.tabular),
                ],
              ),
            ),
          if (orders.length > 5)
            Text('and ${orders.length - 5} more', style: text.bodySmall),
          const SizedBox(height: NahumSpace.md),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const UnpaidScreen()),
            ),
            child: const Text('Collect payments'),
          ),
          CheckboxListTile(
            value: _keepUnpaid,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Keep the rest as unpaid'),
            subtitle: const Text('They stay on the Unpaid list.'),
            onChanged: (v) => setState(() => _keepUnpaid = v ?? false),
          ),
        ],
      ],
      action: FilledButton(
        onPressed: needsDecision ? null : () => _go(_Step.online),
        child: const Text('Next'),
      ),
    );
  }

  Widget _onlineStep(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final unchecked =
        ref.watch(uncheckedPaymentsProvider(_day)).value ?? const [];
    return _layout(
      title: 'Online payments',
      intro: unchecked.isEmpty
          ? 'Every online payment has been checked.'
          : 'Open the GCash, Maya or bank app and find each of these. '
                'You can also check them later from Money.',
      children: [
        for (final p in unchecked)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: NahumSpace.xs),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${p.amount.format()}  ·  ${p.methodName}',
                        style: text.bodyLarge!.tabular,
                      ),
                      Text(
                        [
                          p.what,
                          formatTime(p.at),
                          if (p.reference != null) 'Ref ${p.reference}',
                        ].join('  ·  '),
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      ref.read(dayActionsProvider).markChecked(p.paymentId),
                  child: const Text('Found it'),
                ),
              ],
            ),
          ),
      ],
      action: FilledButton(
        onPressed: () => _go(_Step.count),
        child: Text(unchecked.isEmpty ? 'Next' : 'Next, check later'),
      ),
      onBack: () => _go(_Step.unpaid),
    );
  }

  Widget _countStep(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _layout(
      title: 'Count the cash',
      intro:
          'Count everything in the drawer and type the total. The app '
          'shows what it expected only after you count, so the count stays '
          'honest.',
      children: [
        TextField(
          controller: _counted,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          style: text.headlineSmall!.tabular,
          decoration: const InputDecoration(
            labelText: 'Cash counted',
            prefixText: '₱ ',
          ),
          // A total typed over the count no longer matches the pieces.
          onChanged: (_) => setState(() => _pieces = const {}),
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
      ],
      action: FilledButton(
        onPressed: _countedMoney == null ? null : () => _go(_Step.result),
        child: const Text('See the result'),
      ),
      onBack: () => _go(_Step.online),
    );
  }

  Widget _resultStep(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final summary = ref.watch(dayMoneyProvider(_day)).value;
    final float = ref.watch(lastFloatProvider).value;
    if (summary == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final counted = _countedMoney!;
    final expected = summary.cash.expected;
    final diff = summary.cash.difference(counted);
    final verdict = diff.isZero
        ? 'Exactly right.'
        : diff.isNegative
        ? 'Short by ${(-diff).format()}.'
        : 'Over by ${diff.format()}.';

    Widget line(String label, Money amount, {bool strong = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: NahumSpace.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: strong ? text.titleMedium : text.bodyLarge,
            ),
          ),
          Text(
            amount.format(),
            style: (strong ? text.titleMedium! : text.bodyLarge!).tabular,
          ),
        ],
      ),
    );

    return _layout(
      title: verdict,
      intro: diff.isZero
          ? 'The drawer matches the sales.'
          : 'Count once more if you can. If it is still off, write what '
                'might have happened. It helps spot patterns, not blame.',
      children: [
        line('Expected', expected),
        line('Counted', counted),
        const Divider(),
        Row(
          children: [
            Expanded(child: Text('Difference', style: text.titleMedium)),
            Text(
              '${diff.isNegative
                  ? '−'
                  : diff.isZero
                  ? ''
                  : '+'}'
              '${(diff.isNegative ? -diff : diff).format()}',
              style: text.titleMedium!.tabular.copyWith(
                color: diff.isZero
                    ? scheme.secondary
                    : diff.isNegative
                    ? scheme.error
                    : scheme.tertiary,
              ),
            ),
          ],
        ),
        if (float != null && counted > float) ...[
          const SizedBox(height: NahumSpace.md),
          Text(_putAway(counted, float), style: text.bodyLarge),
        ],
        const SizedBox(height: NahumSpace.md),
        TextField(
          controller: _note,
          textCapitalization: TextCapitalization.sentences,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Note (optional)',
            hintText: 'Anything to remember about today?',
          ),
        ),
      ],
      action: FilledButton(
        onPressed: _saving ? null : _close,
        child: const Text('Close the day'),
      ),
      onBack: () => _go(_Step.count),
    );
  }

  /// Says so when the backup failed, or when it is time to keep a copy
  /// somewhere other than this device.
  List<Widget> _backupNote(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final canBackUp =
        ref.watch(currentStaffProvider)?.role.canChangeSettings ?? false;
    final due =
        ref
            .watch(backupStatusProvider)
            .value
            ?.copyIsDue(ref.watch(clockProvider)()) ??
        false;
    if (ref.watch(practiceProvider).isOn || _backedUp && !(due && canBackUp)) {
      return const [];
    }
    return [
      Text(
        _backedUp
            ? 'It is time to save a copy of the records somewhere other than '
                  'this device, like a USB drive.'
            : 'The day is closed, but its automatic backup failed. '
                  '${canBackUp ? 'Save a copy now.' : 'Please tell the owner.'}',
        style: text.bodyLarge!.copyWith(color: _backedUp ? null : scheme.error),
        textAlign: TextAlign.center,
      ),
      if (canBackUp) ...[
        const SizedBox(height: NahumSpace.sm),
        OutlinedButton(
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const BackupScreen())),
          child: const Text('Save a copy'),
        ),
      ],
      const SizedBox(height: NahumSpace.md),
    ];
  }

  Widget _doneStep(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Salamat, Nahuman!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'packages/${NahumFonts.package}/${NahumFonts.hand}',
            fontSize: 32,
            color: scheme.primary,
          ),
        ),
        const SizedBox(height: NahumSpace.lg),
        Text(
          '“The LORD is good, a strong hold in the day of trouble; and he '
          'knoweth them that trust in him.”',
          style: text.titleMedium!.copyWith(fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: NahumSpace.xs),
        Text('Nahum 1:7', style: text.bodyMedium, textAlign: TextAlign.center),
        const SizedBox(height: NahumSpace.xl),
        ..._backupNote(context),
        FilledButton(
          onPressed: () => backToRegister(context, ref),
          child: const Text('Done'),
        ),
        if (ref.watch(currentStaffProvider)?.role.canSeeReports ?? false) ...[
          const SizedBox(height: NahumSpace.sm),
          TextButton(
            onPressed: () {
              ref.read(storyDayProvider.notifier).set(_day);
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(builder: (_) => const StoryScreen()),
              );
            },
            child: const Text('Read how the day went'),
          ),
        ],
      ],
    );
  }
}
