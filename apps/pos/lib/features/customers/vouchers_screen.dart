import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../common/forms.dart';
import '../../common/problem.dart';
import '../../data/problem_log.dart';
import '../register/payment.dart';
import '../register/widgets/pay_sheet.dart';
import '../staff/staff_providers.dart';
import 'customer_providers.dart';
import 'settle.dart';

/// Gift vouchers sold and not used up yet.
class VouchersScreen extends ConsumerWidget {
  const VouchersScreen({super.key});

  Future<void> _sell(BuildContext context, WidgetRef ref) async {
    final want = await showDialog<({String name, Money amount})>(
      context: context,
      builder: (_) => const _SellDialog(),
    );
    if (want == null || !context.mounted) return;
    final paid = await showPaySheet(context, due: want.amount, forLater: true);
    if (paid == null || !context.mounted) return;
    try {
      final voucher = await ref
          .read(customerActionsProvider)
          .sellVoucher(want.name, want.amount, paid);
      if (!context.mounted) return;
      await showVoucherCode(
        context,
        code: voucher.code!,
        amount: want.amount,
        name: voucher.name,
        change: paid.received - want.amount,
      );
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (context.mounted) tryAgain(context, 'The voucher was not saved');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vouchers = ref.watch(vouchersProvider);
    final canReturn =
        ref.watch(currentStaffProvider)?.role.canManageAccounts ?? false;
    final text = Theme.of(context).textTheme;
    return FormPage(
      title: 'Gift vouchers',
      bottom: FilledButton.icon(
        onPressed: () => _sell(context, ref),
        icon: const Icon(Icons.card_giftcard),
        label: const Text('Sell a voucher'),
      ),
      children: [
        ...vouchers.when(
          loading: () => const [Center(child: CircularProgressIndicator())],
          error: (e, s) => [
            LoadProblem(
              'Could not load the vouchers.',
              error: e,
              stack: s,
              onRetry: () => ref.invalidate(vouchersProvider),
            ),
          ],
          data: (list) => [
            if (list.isEmpty)
              const EmptyNote(
                title: 'No vouchers to use',
                body:
                    'A voucher is money held until it is spent. It never '
                    'expires, and what is left stays on it.',
              )
            else ...[
              AmountRow(
                'Still to be used',
                Money.sum(list.map((v) => v.balance)).format(),
              ),
              const SizedBox(height: NahumSpace.sm),
              for (final v in list)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${v.code}  ·  ${v.name}',
                    style: text.titleMedium,
                  ),
                  subtitle: Text('Sold ${formatDay(v.createdAt)}'),
                  trailing: Text(
                    v.balance.format(),
                    style: text.titleMedium!.tabular,
                  ),
                  onTap: canReturn ? () => giveBackFlow(context, ref, v) : null,
                ),
              if (canReturn) const Hint('Tap one to give its money back.'),
            ],
          ],
        ),
      ],
    );
  }
}

/// Gives back what is left on a voucher, store credit or deposit.
Future<bool> giveBackFlow(
  BuildContext context,
  WidgetRef ref,
  HeldAccount account, {
  String? reason,
}) async {
  final how = await showDialog<PaymentMethod>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text('Give back ${account.balance.format()} by'),
      children: [
        for (final m in PaymentMethod.defaults)
          SimpleDialogOption(
            padding: const EdgeInsets.symmetric(
              horizontal: NahumSpace.lg,
              vertical: NahumSpace.md,
            ),
            onPressed: () => Navigator.pop(context, m),
            child: Text(m.name),
          ),
      ],
    ),
  );
  if (how == null || !context.mounted) return false;
  final why =
      reason ??
      await askReason(
        context,
        title: 'Why is it given back?',
        body: '${account.balance.format()} by ${how.name}.',
        options: const ['They asked for it', 'Sold by mistake'],
        action: 'Give it back',
      );
  if (why == null || !context.mounted) return false;
  try {
    await ref.read(customerActionsProvider).giveBack(account, how, why);
    return true;
  } catch (e, s) {
    ProblemLog.add(e, s);
    if (context.mounted) tryAgain(context, 'This was not saved');
    return false;
  }
}

class _SellDialog extends StatefulWidget {
  const _SellDialog();

  @override
  State<_SellDialog> createState() => _SellDialogState();
}

class _SellDialogState extends State<_SellDialog> {
  final _name = TextEditingController();
  final _amount = TextEditingController(text: '500');

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = parsePesos(_amount.text);
    final ok =
        amount != null && amount > Money.zero && _name.text.trim().isNotEmpty;
    return AlertDialog(
      title: const Text('Sell a voucher'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Who is it for?'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: NahumSpace.md),
          PesoField(
            controller: _amount,
            label: 'Worth',
            onChanged: () => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: ok
              ? () => Navigator.pop(context, (
                  name: _name.text.trim(),
                  amount: amount,
                ))
              : null,
          child: const Text('Next'),
        ),
      ],
    );
  }
}

/// Shows the code to write on the card given to the customer.
Future<void> showVoucherCode(
  BuildContext context, {
  required String code,
  required Money amount,
  required String name,
  Money change = Money.zero,
}) => showDialog<void>(
  context: context,
  builder: (_) =>
      _WriteCodeDialog(code: code, amount: amount, name: name, change: change),
);

class _WriteCodeDialog extends StatelessWidget {
  const _WriteCodeDialog({
    required this.code,
    required this.amount,
    required this.name,
    required this.change,
  });

  final String code;
  final Money amount;
  final String name;
  final Money change;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      title: const Text('Write this on the voucher'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            code,
            style: text.displaySmall!.copyWith(letterSpacing: 4),
          ),
          Text('${amount.format()} for $name'),
          if (change > Money.zero) ...[
            const SizedBox(height: NahumSpace.md),
            Text('Give ${change.format()} change.', style: text.titleMedium),
          ],
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Written'),
        ),
      ],
    );
  }
}

/// Pays money into a regular's store credit.
Future<void> addCreditFlow(
  BuildContext context,
  WidgetRef ref,
  Customer customer,
) async {
  final amount = await askAmount(
    context,
    title: 'Add store credit',
    helper: 'Money ${customer.name} can use on any order',
  );
  if (amount == null || !context.mounted) return;
  final PaymentResult? paid = await showPaySheet(
    context,
    due: amount,
    forLater: true,
  );
  if (paid == null || !context.mounted) return;
  try {
    await ref
        .read(customerActionsProvider)
        .addCredit(customer, amount, paid: paid);
    final change = paid.received - amount;
    if (change > Money.zero && context.mounted) {
      tell(context, 'Give ${change.format()} change.');
    }
  } catch (e, s) {
    ProblemLog.add(e, s);
    if (context.mounted) tryAgain(context, 'The credit was not saved');
  }
}
