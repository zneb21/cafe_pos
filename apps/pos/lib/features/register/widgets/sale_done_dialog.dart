import 'package:flutter/material.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../receipt/receipt_helper_screen.dart';
import '../checkout.dart';

/// Shown when an order is paid: the change to give, then a thank-you.
class SaleDoneDialog extends StatelessWidget {
  const SaleDoneDialog({
    super.key,
    required this.sale,
    this.actionLabel = 'Next order',
  });

  final Sale sale;
  final String actionLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(
        'Order #${sale.order.number} paid',
        style: text.headlineMedium,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!sale.payment.change.isZero) ...[
            Text('Give change', style: text.titleMedium),
            Text(
              sale.payment.change.format(),
              style: text.displaySmall!.tabular.copyWith(
                color: scheme.secondary,
              ),
            ),
            const SizedBox(height: NahumSpace.md),
          ] else
            Text('Paid by ${sale.payment.method.name}.', style: text.bodyLarge),
          if (!sale.photoSaved)
            Text(
              'The receipt photo could not be kept, but the sale is saved.',
              style: text.bodyMedium!.copyWith(color: scheme.error),
            ),
          const SizedBox(height: NahumSpace.sm),
          Text(
            'Salamat, Nahuman!',
            style: TextStyle(
              fontFamily: 'packages/${NahumFonts.package}/${NahumFonts.hand}',
              fontSize: 22,
              color: scheme.primary,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            final navigator = Navigator.of(context);
            navigator.pop();
            navigator.push(
              MaterialPageRoute<void>(
                builder: (_) => ReceiptHelperScreen(orderId: sale.order.id),
              ),
            );
          },
          child: const Text('Write the receipt'),
        ),
        FilledButton(
          autofocus: true,
          onPressed: () => Navigator.pop(context),
          child: Text(actionLabel),
        ),
      ],
    );
  }
}
