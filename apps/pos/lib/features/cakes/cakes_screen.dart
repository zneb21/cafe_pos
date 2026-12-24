import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../menu_admin/menu_photo.dart';
import '../../common/format.dart';
import '../../common/problem.dart';
import '../../data/problem_log.dart';
import '../../data/providers.dart';
import '../customers/settle.dart';
import '../customers/vouchers_screen.dart';
import '../register/widgets/pay_sheet.dart';
import '../register/widgets/sale_done_dialog.dart';
import 'cake_editor.dart';
import 'cake_providers.dart';

/// Cakes to make and hand over, by the day they are picked up.
class CakesScreen extends ConsumerWidget {
  const CakesScreen({super.key});

  Future<void> _new(BuildContext context, WidgetRef ref) async {
    final cake = await Navigator.of(
      context,
    ).push(MaterialPageRoute<CakeOrder>(builder: (_) => const CakeEditor()));
    if (cake != null && context.mounted) {
      await takeDeposit(context, ref, cake, suggested: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cakes = ref.watch(openCakesProvider);
    final now = ref.watch(clockProvider)();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cakes'),
        actions: [
          BarAction(
            icon: Icons.history,
            label: 'Past cakes',
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const _PastCakes())),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _new(context, ref),
        icon: const Icon(Icons.cake_outlined),
        label: const Text('Take a cake order'),
      ),
      body: cakes.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => LoadProblem(
          'Could not load the cakes.',
          error: e,
          stack: s,
          onRetry: () => ref.invalidate(openCakesProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return const EmptyNote(
              title: 'No cakes on order',
              body:
                  'Take an order with a pick-up time and a deposit. The '
                  'deposit counts as a sale only when the cake is handed '
                  'over.',
            );
          }
          final days = <String, List<CakeOrder>>{};
          for (final c in list) {
            days.putIfAbsent(_day(c.pickupAt, now), () => []).add(c);
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  NahumSpace.md,
                  NahumSpace.md,
                  NahumSpace.md,
                  96,
                ),
                children: [
                  for (final MapEntry(key: day, value: cakes)
                      in days.entries) ...[
                    Text(day, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: NahumSpace.sm),
                    for (final c in cakes) _CakeCard(cake: c),
                    const SizedBox(height: NahumSpace.md),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static String _day(DateTime at, DateTime now) {
    final days = DateTime.utc(
      at.year,
      at.month,
      at.day,
    ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    return switch (days) {
      < 0 => 'Not picked up yet',
      0 => 'Today',
      1 => 'Tomorrow',
      _ => formatDay(at),
    };
  }
}

/// Asks for a deposit and takes it. [suggested] offers half the price and
/// a way to skip, right after taking an order.
Future<void> takeDeposit(
  BuildContext context,
  WidgetRef ref,
  CakeOrder cake, {
  bool suggested = false,
}) async {
  final half = Money((cake.toPay.centavos / 200).round() * 100);
  final amount = await askAmount(
    context,
    title: suggested ? 'Take a deposit now?' : 'Deposit',
    initial: suggested && half > Money.zero ? half : null,
    most: cake.toPay,
    helper: '${cake.toPay.format()} is still to be paid',
    cancel: suggested ? 'No deposit' : 'Cancel',
  );
  if (amount == null || !context.mounted) return;
  final paid = await showPaySheet(context, due: amount, forLater: true);
  if (paid == null || !context.mounted) return;
  try {
    await ref.read(cakeActionsProvider).addDeposit(cake, amount, paid);
    if (!context.mounted) return;
    final change = paid.received - amount;
    tell(
      context,
      [
        '${amount.format()} deposit received.',
        if (change > Money.zero) 'Give ${change.format()} change.',
      ].join(' '),
    );
  } catch (e, s) {
    ProblemLog.add(e, s);
    if (context.mounted) tryAgain(context, 'The deposit was not saved');
  }
}

class _CakeCard extends ConsumerWidget {
  const _CakeCard({required this.cake});

  final CakeOrder cake;

  Future<void> _pickUp(BuildContext context, WidgetRef ref) async {
    final actions = ref.read(cakeActionsProvider);
    final deposit = await actions.deposit(cake);
    if (!context.mounted) return;
    final result = await showPaySheet(
      context,
      due: cake.price,
      customerId: cake.customerId,
      deposit: deposit,
    );
    if (result == null || !context.mounted) return;
    try {
      final sale = await actions.pickUp(cake, result);
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => SaleDoneDialog(sale: sale),
      );
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (context.mounted) tryAgain(context, 'The sale was not saved');
    }
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final actions = ref.read(cakeActionsProvider);
    final reason = await askReason(
      context,
      title: 'Cancel this cake?',
      body: 'For ${cake.name}, ${formatDay(cake.pickupAt)}.',
      options: const ['They changed their mind', 'We cannot make it'],
      action: 'Cancel the cake',
      keep: 'Keep the order',
    );
    if (reason == null || !context.mounted) return;

    if (cake.deposit > Money.zero) {
      final what = await showDialog<_DepositEnd>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text('What about the ${cake.deposit.format()} deposit?'),
          children: [
            for (final e in _DepositEnd.values)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: NahumSpace.lg,
                ),
                leading: Icon(e.icon),
                title: Text(e.label),
                subtitle: Text(e.explained),
                onTap: () => Navigator.pop(context, e),
              ),
          ],
        ),
      );
      if (what == null || !context.mounted) return;
      try {
        switch (what) {
          case _DepositEnd.giveBack:
            final account = await actions.deposit(cake);
            if (!context.mounted) return;
            final done = await giveBackFlow(
              context,
              ref,
              account!,
              reason: 'Cake cancelled: $reason',
            );
            if (!done) return;
          case _DepositEnd.voucher:
            final code = await actions.toVoucher(cake);
            if (!context.mounted) return;
            await showVoucherCode(
              context,
              code: code,
              amount: cake.deposit,
              name: cake.name,
            );
          case _DepositEnd.keep:
            await actions.keepDeposit(cake);
        }
      } catch (e, s) {
        ProblemLog.add(e, s);
        if (context.mounted) tryAgain(context, 'The cake was not cancelled');
        return;
      }
    }
    await actions.cancel(cake, reason);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final actions = ref.read(cakeActionsProvider);
    final late = cake.pickupAt.isBefore(ref.watch(clockProvider)());
    return Card(
      margin: const EdgeInsets.only(bottom: NahumSpace.sm),
      child: Padding(
        padding: const EdgeInsets.all(NahumSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        late
                            ? '${formatDay(cake.pickupAt)}, '
                                  '${formatTime(cake.pickupAt)}'
                            : formatTime(cake.pickupAt),
                        style: text.titleMedium!.copyWith(
                          color: late ? scheme.error : scheme.primary,
                        ),
                      ),
                      Text(cake.name, style: text.titleLarge),
                      Text(cake.details, style: text.bodyLarge),
                      if (cake.dedication != null)
                        Text('“${cake.dedication}”', style: text.bodyLarge),
                      if (cake.phone != null)
                        Text(cake.phone!, style: text.bodyMedium),
                    ],
                  ),
                ),
                if (cake.photo != null)
                  if (ref.watch(pictureProvider(cake.photo!)).value
                      case final bytes?)
                    Padding(
                      padding: const EdgeInsets.only(left: NahumSpace.sm),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          bytes,
                          width: 88,
                          height: 88,
                          fit: BoxFit.cover,
                          semanticLabel: 'The design of the cake',
                        ),
                      ),
                    ),
              ],
            ),
            const SizedBox(height: NahumSpace.sm),
            AmountRow('To pay', cake.toPay.format(), style: text.titleLarge),
            if (cake.deposit > Money.zero)
              Text(
                'After the ${cake.deposit.format()} deposit',
                style: text.bodyMedium,
              ),
            const SizedBox(height: NahumSpace.sm),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: NahumSpace.sm,
                    runSpacing: NahumSpace.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton(
                        onPressed: () => _pickUp(context, ref),
                        child: const Text('Pick up'),
                      ),
                      FilterChip(
                        label: Text(cake.isReady ? 'Made' : 'To make'),
                        selected: cake.isReady,
                        onSelected: (v) => actions.setReady(cake, v),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<VoidCallback>(
                  tooltip: 'More',
                  onSelected: (a) => a(),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CakeEditor(cake: cake),
                        ),
                      ),
                      child: const Text('Change'),
                    ),
                    if (!cake.toPay.isZero)
                      PopupMenuItem(
                        value: () => takeDeposit(context, ref, cake),
                        child: const Text('Add a deposit'),
                      ),
                    PopupMenuItem(
                      value: () => _cancel(context, ref),
                      child: const Text('Cancel the cake'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum _DepositEnd {
  giveBack('Give it back', 'Cash or a transfer', Icons.undo),
  voucher(
    'Turn it into a gift voucher',
    'They can spend it on anything',
    Icons.card_giftcard,
  ),
  keep('Keep it', 'It counts as a sale today', Icons.storefront_outlined);

  const _DepositEnd(this.label, this.explained, this.icon);

  final String label;
  final String explained;
  final IconData icon;
}

class _PastCakes extends ConsumerWidget {
  const _PastCakes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cakes = ref.watch(pastCakesProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Past cakes')),
      body: cakes == null
          ? const Center(child: CircularProgressIndicator())
          : cakes.isEmpty
          ? const EmptyNote(title: 'None yet')
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  children: [
                    for (final c in cakes)
                      ListTile(
                        title: Text('${c.name}  ·  ${c.details}'),
                        subtitle: Text(
                          c.cancelledAt != null
                              ? 'Cancelled ${formatDay(c.cancelledAt!)}'
                              : 'Picked up, due ${formatDay(c.pickupAt)}',
                        ),
                        trailing: Text(c.price.format()),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
