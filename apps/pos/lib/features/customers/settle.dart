import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../common/forms.dart';
import '../../data/problem_log.dart';
import '../register/widgets/pay_sheet.dart';
import 'customer_providers.dart';

/// Takes one payment for all of a person's unpaid [orders], or part of it.
Future<void> settleFlow(
  BuildContext context,
  WidgetRef ref,
  List<Order> orders,
) async {
  final owed = Money.sum(orders.map((o) => o.balance));
  final amount = await askAmount(
    context,
    title: 'How much are they paying?',
    initial: owed,
    most: owed,
    helper: 'The oldest order is paid first',
  );
  if (amount == null || !context.mounted) return;
  final paid = await showPaySheet(
    context,
    due: amount,
    customerId: orders.first.customerId,
    photos: false,
  );
  if (paid == null || !context.mounted) return;
  try {
    final change = await ref
        .read(customerActionsProvider)
        .settle(orders, amount, paid);
    if (!context.mounted) return;
    final left = owed - amount;
    tell(
      context,
      [
        '${amount.format()} received.',
        if (!change.isZero) 'Give ${change.format()} change.',
        left.isZero ? 'All paid.' : '${left.format()} is still owed.',
      ].join(' '),
    );
  } catch (e, s) {
    ProblemLog.add(e, s);
    if (context.mounted) tryAgain(context, 'The payment was not saved');
  }
}

/// Gives up on [orders], with a reason. They count as a loss.
Future<void> writeOffFlow(
  BuildContext context,
  WidgetRef ref,
  List<Order> orders,
) async {
  final owed = Money.sum(orders.map((o) => o.balance));
  final reason = await askReason(
    context,
    title: 'Give up on ${owed.format()}?',
    body:
        'It stops being owed and counts as a loss in Reports. This is '
        'written in Activity.',
    options: const ['Cannot reach them', 'Agreed to let it go'],
    action: 'Give up on it',
  );
  if (reason == null || !context.mounted) return;
  try {
    await ref.read(customerActionsProvider).writeOff(orders, reason);
  } catch (e, s) {
    ProblemLog.add(e, s);
    if (context.mounted) tryAgain(context, 'This was not saved');
  }
}

/// Copies a polite reminder, for whichever app the owner messages with.
Future<void> copyReminder(
  BuildContext context,
  WidgetRef ref,
  List<Order> orders,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final words = await ref.read(customerActionsProvider).reminder(orders);
  await Clipboard.setData(ClipboardData(text: words));
  messenger.showSnackBar(
    const SnackBar(content: Text('Reminder copied. Paste it in a message.')),
  );
}

void tryAgain(BuildContext context, String what) =>
    tell(context, '$what. Try again.');

/// Shows [words] at once, in place of any older message.
void tell(BuildContext context, String words) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(words)));

/// Asks for an amount of money, at most [most]. Null if cancelled.
Future<Money?> askAmount(
  BuildContext context, {
  required String title,
  Money? initial,
  Money? most,
  String? helper,
  String cancel = 'Cancel',
}) => showDialog<Money>(
  context: context,
  builder: (_) => _AmountDialog(
    title: title,
    initial: initial,
    most: most,
    helper: helper,
    cancel: cancel,
  ),
);

class _AmountDialog extends StatefulWidget {
  const _AmountDialog({
    required this.title,
    required this.initial,
    required this.most,
    required this.helper,
    required this.cancel,
  });

  final String title;
  final Money? initial;
  final Money? most;
  final String? helper;
  final String cancel;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  late final _amount = TextEditingController(
    text: widget.initial == null
        ? ''
        : (widget.initial!.centavos / 100).toStringAsFixed(2),
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = parsePesos(_amount.text);
    final most = widget.most;
    final tooMuch = value != null && most != null && value > most;
    final ok = value != null && value > Money.zero && !tooMuch;
    return AlertDialog(
      title: Text(widget.title),
      content: PesoField(
        controller: _amount,
        label: 'Amount',
        helper: tooMuch ? 'No more than ${most.format()}' : widget.helper,
        onChanged: () => setState(() {}),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(widget.cancel),
        ),
        FilledButton(
          onPressed: ok ? () => Navigator.pop(context, value) : null,
          child: const Text('Next'),
        ),
      ],
    );
  }
}

/// Asks for a reason, one tap for the common ones. Null if cancelled.
Future<String?> askReason(
  BuildContext context, {
  required String title,
  required String body,
  required List<String> options,
  required String action,
  String keep = 'Cancel',
}) => showDialog<String>(
  context: context,
  builder: (_) => _ReasonDialog(
    title: title,
    body: body,
    options: options,
    action: action,
    keep: keep,
  ),
);

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    required this.title,
    required this.body,
    required this.options,
    required this.action,
    required this.keep,
  });

  final String title;
  final String body;
  final List<String> options;
  final String action;
  final String keep;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reason = _reason.text.trim();
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.body),
              const SizedBox(height: NahumSpace.md),
              Wrap(
                spacing: NahumSpace.sm,
                runSpacing: NahumSpace.sm,
                children: [
                  for (final o in widget.options)
                    ChoiceChip(
                      label: Text(o),
                      selected: reason == o,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _reason.text = o),
                    ),
                ],
              ),
              const SizedBox(height: NahumSpace.md),
              TextField(
                controller: _reason,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Reason'),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(widget.keep),
        ),
        FilledButton(
          onPressed: reason.isEmpty
              ? null
              : () => Navigator.pop(context, reason),
          child: Text(widget.action),
        ),
      ],
    );
  }
}
