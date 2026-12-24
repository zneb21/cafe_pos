import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/providers.dart';
import '../audit/audit.dart';
import '../order_refresh.dart';
import '../staff/staff_providers.dart';
import '../../data/problem_log.dart';

final orderActionsProvider = Provider<OrderActions>(OrderActions.new);

/// Voids and refunds: saved, logged, and the screens refreshed.
class OrderActions {
  OrderActions(this._ref);

  final Ref _ref;

  /// [wasMade] says its ingredients are gone and count as waste.
  Future<Order> voidOrder(
    Order order,
    String reason, {
    bool wasMade = false,
  }) async {
    final now = _ref.read(clockProvider)();
    final voided = order.voidWithRefunds(
      reason,
      at: now,
      staffId: _ref.read(currentStaffProvider)?.id,
    );
    await _ref
        .read(databaseProvider)
        .saveOrder(voided, wasMade: wasMade, at: now);
    final refunded = voided.refunded - order.refunded;
    await _ref
        .read(auditProvider)
        .record(
          AuditAction.orderVoided,
          [
            'Order #${order.number}: ${reason.trim()}',
            if (refunded > Money.zero) 'Gave back ${refunded.format()}',
            if (wasMade) 'It was already made',
          ].join('. '),
          orderId: order.id,
          amount: order.total,
        );
    _refresh();
    return voided;
  }

  Future<Order> refund(
    Order order, {
    required PaymentMethod method,
    required Money amount,
    required String reason,
  }) async {
    final refunded = order.refund(
      method: method,
      amount: amount,
      at: _ref.read(clockProvider)(),
      reason: reason,
      staffId: _ref.read(currentStaffProvider)?.id,
    );
    await _ref.read(databaseProvider).saveOrder(refunded);
    await _ref
        .read(auditProvider)
        .record(
          AuditAction.refundGiven,
          'Order #${order.number}, by ${method.name}: ${reason.trim()}',
          orderId: order.id,
          amount: amount,
        );
    _refresh();
    return refunded;
  }

  void _refresh() => refreshAfterOrderChange(_ref);
}

/// Common reasons, one tap away. Anything else can be typed.
const _voidReasons = [
  'Made by mistake',
  'Customer changed their mind',
  'Customer left without paying',
];
const _refundReasons = ['Wrong order', 'Spilled or damaged', 'Item ran out'];

/// Asks for a reason, then voids. Logged under whoever is signed in.
Future<void> voidOrderFlow(
  BuildContext context,
  WidgetRef ref,
  Order order,
) async {
  final result = await showDialog<({String reason, bool wasMade})>(
    context: context,
    builder: (_) => _VoidDialog(order: order),
  );
  if (result == null || !context.mounted) return;
  try {
    await ref
        .read(orderActionsProvider)
        .voidOrder(order, result.reason, wasMade: result.wasMade);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order #${order.number} is voided.')),
      );
    }
  } catch (e) {
    if (context.mounted) _failed(context, 'The void was not saved', e);
  }
}

/// Asks for how much, which way and why, then refunds.
Future<void> refundFlow(
  BuildContext context,
  WidgetRef ref,
  Order order,
) async {
  final result = await showDialog<_RefundResult>(
    context: context,
    builder: (_) => _RefundDialog(order: order),
  );
  if (result == null || !context.mounted) return;
  try {
    await ref
        .read(orderActionsProvider)
        .refund(
          order,
          method: result.method,
          amount: result.amount,
          reason: result.reason,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Give back ${result.amount.format()} by ${result.method.name}.',
          ),
        ),
      );
    }
  } catch (e) {
    if (context.mounted) _failed(context, 'The refund was not saved', e);
  }
}

void _failed(BuildContext context, String what, Object e) {
  ProblemLog.add(e);
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('$what. Try again.')));
}

/// What is left to give back, per method it was paid with.
List<(PaymentMethod, Money)> refundable(Order order) {
  final methods = <String, PaymentMethod>{
    for (final p in order.payments) p.method.id: p.method,
  };
  return [
    for (final m in methods.values)
      if (order.refundableBy(m) > Money.zero) (m, order.refundableBy(m)),
  ];
}

class _ReasonField extends StatelessWidget {
  const _ReasonField({
    required this.controller,
    required this.options,
    required this.onChanged,
  });

  final TextEditingController controller;
  final List<String> options;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: NahumSpace.sm,
          runSpacing: NahumSpace.sm,
          children: [
            for (final r in options)
              ChoiceChip(
                label: Text(r),
                selected: controller.text == r,
                showCheckmark: false,
                onSelected: (_) {
                  controller.text = r;
                  onChanged();
                },
              ),
          ],
        ),
        const SizedBox(height: NahumSpace.md),
        TextField(
          controller: controller,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Reason',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => onChanged(),
        ),
      ],
    );
  }
}

class _VoidDialog extends StatefulWidget {
  const _VoidDialog({required this.order});

  final Order order;

  @override
  State<_VoidDialog> createState() => _VoidDialogState();
}

class _VoidDialogState extends State<_VoidDialog> {
  final _reason = TextEditingController();

  /// Guessed from the making queue, and easy to change.
  late bool _wasMade = widget.order.prepStage != PrepStage.queued;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final back = refundable(widget.order);
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text('Void order #${widget.order.number}?'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                back.isEmpty
                    ? 'Nothing was paid, so nothing is given back.'
                    : 'Give the customer back:',
                style: text.bodyLarge,
              ),
              for (final (m, amount) in back)
                Padding(
                  padding: const EdgeInsets.only(top: NahumSpace.xs),
                  child: Row(
                    children: [
                      Expanded(child: Text(m.name, style: text.titleMedium)),
                      Text(amount.format(), style: text.titleMedium!.tabular),
                    ],
                  ),
                ),
              const SizedBox(height: NahumSpace.lg),
              _ReasonField(
                controller: _reason,
                options: _voidReasons,
                onChanged: () => setState(() {}),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('It was already made'),
                subtitle: Text(
                  _wasMade
                      ? 'What went into it counts as thrown away.'
                      : 'What it needs goes back into stock.',
                ),
                value: _wasMade,
                onChanged: (v) => setState(() => _wasMade = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Keep the order'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: _reason.text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, (
                  reason: _reason.text.trim(),
                  wasMade: _wasMade,
                )),
          child: const Text('Void order'),
        ),
      ],
    );
  }
}

final class _RefundResult {
  const _RefundResult(this.method, this.amount, this.reason);

  final PaymentMethod method;
  final Money amount;
  final String reason;
}

class _RefundDialog extends StatefulWidget {
  const _RefundDialog({required this.order});

  final Order order;

  @override
  State<_RefundDialog> createState() => _RefundDialogState();
}

class _RefundDialogState extends State<_RefundDialog> {
  late final _options = refundable(widget.order);
  late (PaymentMethod, Money) _choice = _options.first;
  final _amount = TextEditingController();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  Money? get _value {
    final v = double.tryParse(_amount.text);
    if (v == null || v <= 0) return null;
    return Money((v * 100).round());
  }

  @override
  Widget build(BuildContext context) {
    final value = _value;
    final tooMuch = value != null && value > _choice.$2;
    final ok = value != null && !tooMuch && _reason.text.trim().isNotEmpty;

    return AlertDialog(
      title: Text('Refund on order #${widget.order.number}'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Money goes back the way it was paid.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: NahumSpace.sm),
              Wrap(
                spacing: NahumSpace.sm,
                runSpacing: NahumSpace.sm,
                children: [
                  for (final o in _options)
                    ChoiceChip(
                      label: Text('${o.$1.name}  ·  up to ${o.$2.format()}'),
                      selected: o.$1.id == _choice.$1.id,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _choice = o),
                    ),
                ],
              ),
              const SizedBox(height: NahumSpace.md),
              TextField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                decoration: InputDecoration(
                  labelText: 'Amount to give back',
                  prefixText: '₱ ',
                  errorText: tooMuch
                      ? 'Only ${_choice.$2.format()} was paid by '
                            '${_choice.$1.name}'
                      : null,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => setState(
                    () => _amount.text = (_choice.$2.centavos / 100)
                        .toStringAsFixed(2),
                  ),
                  child: Text('All of it: ${_choice.$2.format()}'),
                ),
              ),
              const SizedBox(height: NahumSpace.sm),
              _ReasonField(
                controller: _reason,
                options: _refundReasons,
                onChanged: () => setState(() {}),
              ),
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
          onPressed: ok
              ? () => Navigator.pop(
                  context,
                  _RefundResult(_choice.$1, value, _reason.text.trim()),
                )
              : null,
          child: const Text('Refund'),
        ),
      ],
    );
  }
}
