import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/day_choice.dart';
import '../../data/providers.dart';
import '../day/day_providers.dart';
import '../payments/payment_photos.dart';
import '../payments/payment_photos_screen.dart';
import '../unpaid/unpaid_screen.dart';
import 'cash_history_screen.dart';
import 'money_providers.dart';
import '../../common/problem.dart';

/// "How much should I have, and where is it?" for one business day.
class MoneyScreen extends ConsumerWidget {
  const MoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(moneySummaryProvider);
    return NahumPage(
      appBar: AppBar(title: const Text('Money')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: ListView(
            padding: const EdgeInsets.all(NahumSpace.md),
            children: [
              DayPickerBar(provider: moneyDayProvider),
              ...summary.when(
                data: (s) => [
                  _Alerts(summary: s),
                  _CashCard(cash: s.cash),
                  _OnlineCard(summary: s),
                  _SalesCard(summary: s),
                  _HeldCard(summary: s),
                ],
                loading: () => const [
                  Padding(
                    padding: EdgeInsets.all(NahumSpace.xl),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
                error: (e, s) => [
                  LoadProblem(
                    'Could not add up the money.',
                    error: e,
                    stack: s,
                    onRetry: () => ref.invalidate(moneySummaryProvider),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Alerts extends ConsumerWidget {
  const _Alerts({required this.summary});

  final MoneySummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unchecked = summary.uncheckedReferences;
    final overLimit = summary.cash.expected > drawerLimit;
    if (unchecked == 0 && !overLimit) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: NahumSpace.sm),
      child: Column(
        children: [
          if (overLimit)
            _AlertTile(
              icon: Icons.savings_outlined,
              text:
                  'The drawer is over ${drawerLimit.format()}. '
                  'Consider moving some cash to the safe.',
              color: scheme.tertiaryContainer,
            ),
          if (unchecked > 0)
            _AlertTile(
              icon: Icons.fact_check_outlined,
              text: unchecked == 1
                  ? '1 online payment is not checked yet.'
                  : '$unchecked online payments are not checked yet.',
              color: scheme.secondaryContainer,
              onTap: () {
                ref
                    .read(photoFilterProvider.notifier)
                    .setDay(ref.read(moneyDayProvider));
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PaymentPhotosScreen(),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({
    required this.icon,
    required this.text,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String text;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      margin: const EdgeInsets.only(bottom: NahumSpace.sm),
      child: ListTile(
        leading: Icon(icon),
        title: Text(text),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children, this.action});

  final String title;
  final List<Widget> children;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(top: NahumSpace.md),
      child: Padding(
        padding: const EdgeInsets.all(NahumSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: text.titleLarge)),
                ?action,
              ],
            ),
            const SizedBox(height: NahumSpace.sm),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.amount, {this.sign = '', this.strong = false});

  final String label;
  final Money amount;
  final String sign;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final style = strong ? text.titleMedium! : text.bodyLarge!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NahumSpace.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text('$sign${amount.format()}', style: style.tabular),
        ],
      ),
    );
  }
}

class _CashCard extends ConsumerWidget {
  const _CashCard({required this.cash});

  final CashOnHand cash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final isToday = ref.read(moneyDayProvider.notifier).isToday;
    // The drawer was counted: moving cash now would make that count wrong.
    final counted = ref.watch(todayRowProvider).value?.closedAt != null;

    return _Section(
      title: 'Cash in the drawer',
      action: TextButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const CashHistoryScreen()),
        ),
        child: const Text('Past counts'),
      ),
      children: [
        Text(
          cash.expected.format(),
          style: text.displaySmall!.tabular.copyWith(color: scheme.primary),
        ),
        Text(
          isToday && counted ? 'should have been there' : 'should be there now',
          style: text.bodyMedium,
        ),
        const SizedBox(height: NahumSpace.sm),
        _Line('Starting cash', cash.float),
        _Line('Cash sales, after change', cash.cashSales, sign: '+ '),
        if (!cash.cashForLater.isZero)
          _Line('Deposits, vouchers and credit', cash.cashForLater, sign: '+ '),
        if (!cash.cashIn.isZero) _Line('Cash in', cash.cashIn, sign: '+ '),
        if (!cash.payOuts.isZero)
          _Line('Paid out and expenses', cash.payOuts, sign: '− '),
        if (!cash.safeDrops.isZero)
          _Line('Moved to the safe', cash.safeDrops, sign: '− '),
        if (!cash.cashRefunds.isZero)
          _Line('Cash refunds', cash.cashRefunds, sign: '− '),
        if (isToday && !counted) ...[
          const SizedBox(height: NahumSpace.sm),
          Wrap(
            spacing: NahumSpace.sm,
            runSpacing: NahumSpace.sm,
            children: [
              for (final kind in CashMovementKind.values)
                OutlinedButton(
                  onPressed: () => _recordMovement(context, ref, kind),
                  child: Text(_movementLabel(kind)),
                ),
            ],
          ),
        ],
      ],
    );
  }

  static String _movementLabel(CashMovementKind kind) => switch (kind) {
    CashMovementKind.cashIn => 'Cash in',
    CashMovementKind.payOut => 'Pay out',
    CashMovementKind.safeDrop => 'Move to safe',
  };

  Future<void> _recordMovement(
    BuildContext context,
    WidgetRef ref,
    CashMovementKind kind,
  ) async {
    final movement = await showDialog<CashMovement>(
      context: context,
      builder: (_) => _MovementDialog(
        kind: kind,
        title: _movementLabel(kind),
        now: ref.read(clockProvider)(),
      ),
    );
    if (movement == null) return;
    await ref.read(databaseProvider).addCashMovement(movement);
    ref.invalidate(moneySummaryProvider);
    ref.invalidate(dayMoneyProvider);
  }
}

class _MovementDialog extends StatefulWidget {
  const _MovementDialog({
    required this.kind,
    required this.title,
    required this.now,
  });

  final CashMovementKind kind;
  final String title;
  final DateTime now;

  @override
  State<_MovementDialog> createState() => _MovementDialogState();
}

class _MovementDialogState extends State<_MovementDialog> {
  final _amount = TextEditingController();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  Money? get _money {
    final pesos = double.tryParse(_amount.text);
    if (pesos == null || pesos <= 0) return null;
    return Money((pesos * 100).round());
  }

  bool get _valid => _money != null && _reason.text.trim().isNotEmpty;

  String get _hint => switch (widget.kind) {
    CashMovementKind.cashIn => 'e.g. more coins for change',
    CashMovementKind.payOut => 'e.g. bought ice',
    CashMovementKind.safeDrop => 'e.g. end of lunch rush',
  };

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            decoration: const InputDecoration(
              labelText: 'Amount',
              prefixText: '₱ ',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: NahumSpace.md),
          TextField(
            controller: _reason,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: 'Reason', hintText: _hint),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _valid
              ? () => Navigator.pop(
                  context,
                  CashMovement(
                    kind: widget.kind,
                    amount: _money!,
                    at: widget.now,
                    reason: _reason.text.trim(),
                  ),
                )
              : null,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _OnlineCard extends StatelessWidget {
  const _OnlineCard({required this.summary});

  final MoneySummary summary;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final online = [
      for (final m in summary.byMethod)
        if (m.method.kind != PaymentKind.cash) m,
    ];

    return _Section(
      title: 'Online and other payments',
      children: [
        if (online.isEmpty)
          Text('None yet.', style: text.bodyMedium)
        else ...[
          for (final m in online)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: NahumSpace.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.method.name, style: text.bodyLarge),
                        Text(
                          [
                            m.count == 1 ? '1 payment' : '${m.count} payments',
                            if (m.unchecked > 0) '${m.unchecked} not checked',
                            if (!m.refunded.isZero)
                              '${m.refunded.format()} refunded',
                            if (!m.estimatedFee.isZero)
                              'about ${m.estimatedFee.format()} in fees',
                          ].join('  ·  '),
                          style: text.bodySmall!.copyWith(
                            color: m.unchecked > 0
                                ? scheme.error
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(m.net.format(), style: text.bodyLarge!.tabular),
                ],
              ),
            ),
          const Divider(),
          _Line(
            'Total online',
            Money.sum(online.map((m) => m.net)),
            strong: true,
          ),
        ],
      ],
    );
  }
}

class _SalesCard extends StatelessWidget {
  const _SalesCard({required this.summary});

  final MoneySummary summary;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    return _Section(
      title: 'Sales and collected',
      action: s.outstanding.isZero
          ? null
          : TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const UnpaidScreen()),
              ),
              child: const Text('See unpaid'),
            ),
      children: [
        _Line('Sales', s.sales, strong: true),
        _Line('Money collected', s.collected, strong: true),
        if (!s.collectedFromEarlier.isZero)
          _Line('  of it from earlier days', s.collectedFromEarlier),
        if (!s.paidFromHeld.isZero)
          _Line('Paid with vouchers, credit, deposits', s.paidFromHeld),
        if (!s.writtenOff.isZero) _Line('Given up on', s.writtenOff),
        _Line('Not yet paid from this day', s.newUnpaid),
        _Line('Still owed, all days', s.outstanding),
      ],
    );
  }
}

/// Deposits, vouchers and store credit: in hand, but not sales yet.
class _HeldCard extends StatelessWidget {
  const _HeldCard({required this.summary});

  final MoneySummary summary;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    if (s.held.isZero && s.forLater.isZero && s.forLaterReturned.isZero) {
      return const SizedBox.shrink();
    }
    return _Section(
      title: 'Held for later',
      children: [
        Text(
          'Received, but not sales until it is used.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        if (!s.forLater.isZero) _Line('Received this day', s.forLater),
        if (!s.forLaterReturned.isZero)
          _Line('Given back this day', s.forLaterReturned, sign: '− '),
        if (!s.paidFromHeld.isZero)
          _Line('Used on orders this day', s.paidFromHeld, sign: '− '),
        _Line('Held now', s.held, strong: true),
      ],
    );
  }
}
