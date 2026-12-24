import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../../data/providers.dart';

/// Asks for the code on a voucher and finds it. Null if cancelled.
Future<HeldAccount?> askVoucher(BuildContext context) =>
    showDialog<HeldAccount>(
      context: context,
      builder: (_) => const _VoucherDialog(),
    );

class _VoucherDialog extends ConsumerStatefulWidget {
  const _VoucherDialog();

  @override
  ConsumerState<_VoucherDialog> createState() => _VoucherDialogState();
}

class _VoucherDialogState extends ConsumerState<_VoucherDialog> {
  final _code = TextEditingController();
  String? _problem;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _find() async {
    final found = await ref.read(databaseProvider).voucherByCode(_code.text);
    if (!mounted) return;
    if (found == null) {
      setState(() => _problem = 'No voucher has this code.');
    } else if (found.balance <= Money.zero) {
      setState(() => _problem = 'This voucher is already used up.');
    } else {
      Navigator.pop(context, found);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Gift voucher'),
      content: TextField(
        controller: _code,
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(
          labelText: 'Code on the voucher',
          errorText: _problem,
        ),
        onChanged: (_) => setState(() => _problem = null),
        onSubmitted: (_) => _find(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _code.text.trim().isEmpty ? null : _find,
          child: const Text('Use it'),
        ),
      ],
    );
  }
}

/// What was taken from held money, one line each, with a way to undo it.
class HeldUsed extends StatelessWidget {
  const HeldUsed({super.key, required this.used, required this.onRemove});

  final List<({HeldAccount account, Money amount})> used;
  final void Function(HeldAccount) onRemove;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final (:account, :amount) in used)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [account.kind.label, ?account.code].join(' '),
                      style: text.titleSmall,
                    ),
                    Text(
                      account.balance == amount
                          ? 'All of it'
                          : '${(account.balance - amount).format()} stays on it',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
              Text('− ${amount.format()}', style: text.titleMedium!.tabular),
              IconButton(
                tooltip: 'Do not use the ${account.kind.label.toLowerCase()}',
                onPressed: () => onRemove(account),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
      ],
    );
  }
}
