import 'package:flutter/material.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

/// Saves the order unpaid: a tab for today, or on a regular's account.
typedef PayLaterChoice = ({String name, PayLater kind});

/// Asks for the customer's name, and for a regular with an account, whether
/// to charge it. Null if cancelled.
Future<PayLaterChoice?> askPayLater(
  BuildContext context, {
  required Money amount,
  String? initial,
  CustomerCard? card,
}) => showDialog<PayLaterChoice>(
  context: context,
  builder: (_) => _PayLaterDialog(amount: amount, initial: initial, card: card),
);

class _PayLaterDialog extends StatefulWidget {
  const _PayLaterDialog({required this.amount, this.initial, this.card});

  final Money amount;
  final String? initial;
  final CustomerCard? card;

  @override
  State<_PayLaterDialog> createState() => _PayLaterDialogState();
}

class _PayLaterDialogState extends State<_PayLaterDialog> {
  late final _name = TextEditingController(text: widget.initial);
  PayLater _kind = PayLater.tab;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid => _name.text.trim().isNotEmpty;

  void _save() {
    if (_valid) {
      Navigator.pop(context, (name: _name.text.trim(), kind: _kind));
    }
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final text = Theme.of(context).textTheme;
    final refused = card?.customer.cannotCharge(widget.amount, owed: card.owed);
    return AlertDialog(
      title: const Text('Pay later'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'The order is saved and still gets made. '
                'You\'ll find it under Unpaid.',
              ),
              const SizedBox(height: NahumSpace.md),
              if (card == null)
                TextField(
                  controller: _name,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(labelText: 'Customer name'),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _save(),
                )
              else ...[
                Text(card.customer.name, style: text.titleLarge),
                if (card.owed > Money.zero)
                  Text('Already owes ${card.owed.format()}'),
                const SizedBox(height: NahumSpace.sm),
                if (card.customer.canCharge) ...[
                  Wrap(
                    spacing: NahumSpace.sm,
                    runSpacing: NahumSpace.sm,
                    children: [
                      ChoiceChip(
                        label: const Text('Pays today'),
                        selected: _kind == PayLater.tab,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _kind = PayLater.tab),
                      ),
                      ChoiceChip(
                        label: const Text('On their account'),
                        selected: _kind == PayLater.account,
                        showCheckmark: false,
                        onSelected: refused != null
                            ? null
                            : (_) => setState(() => _kind = PayLater.account),
                      ),
                    ],
                  ),
                  if (refused != null) ...[
                    const SizedBox(height: NahumSpace.sm),
                    Text(refused, style: text.bodyMedium),
                  ],
                ],
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _valid ? _save : null,
          child: const Text('Save order'),
        ),
      ],
    );
  }
}
