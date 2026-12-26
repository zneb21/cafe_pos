import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../shell/counter_navigator.dart';
import 'cart.dart';
import 'split_bill_screen.dart';

/// Opens a saved, unpaid order on the register to add items to it.
Future<void> addItemsTo(
  BuildContext context,
  WidgetRef ref,
  Order order,
) async {
  final cart = ref.read(cartProvider);
  if (!cart.isEmpty && cart.editing?.id != order.id) {
    final replace = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Put the current order aside?'),
        content: Text(
          'The register has items that are not saved. Opening order '
          '#${order.number} clears them.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep them'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Open #${order.number}'),
          ),
        ],
      ),
    );
    if (replace != true || !context.mounted) return;
  }
  ref.read(cartProvider.notifier).resume(order);
  backToRegister(context, ref);
}

void openSplitBill(BuildContext context, Order order) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SplitBillScreen(orderId: order.id),
      ),
    );
