import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../history/history_providers.dart';
import 'checkout.dart';
import 'widgets/pay_sheet.dart';
import 'widgets/sale_done_dialog.dart';
import '../../common/problem.dart';
import '../../data/problem_log.dart';

enum _Way { equally, items, amount }

/// Pays one order part by part: equal shares, chosen items, or any amount.
class SplitBillScreen extends ConsumerStatefulWidget {
  const SplitBillScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<SplitBillScreen> createState() => _SplitBillScreenState();
}

class _SplitBillScreenState extends ConsumerState<SplitBillScreen> {
  _Way _way = _Way.equally;
  int _people = 2;
  final Set<int> _items = {};
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  /// This part, never more than what is left.
  Money? _part(Order order) {
    final Money want;
    switch (_way) {
      case _Way.equally:
        final shares = splitEqually(order.total, _people);
        final paidParts = order.payments.length;
        want = shares[paidParts < _people ? paidParts : _people - 1];
      case _Way.items:
        if (_items.isEmpty) return null;
        want = itemsShare(order, _items);
      case _Way.amount:
        final v = double.tryParse(_amount.text);
        if (v == null || v <= 0) return null;
        want = Money((v * 100).round());
    }
    if (want.isZero) return null;
    return want > order.balance ? order.balance : want;
  }

  Future<void> _pay(Order order, Money part) async {
    final result = await showPaySheet(
      context,
      due: part,
      customerId: order.customerId,
    );
    if (result == null || !mounted) return;
    final Sale sale;
    try {
      sale = await ref
          .read(checkoutProvider)
          .settle(order, result, portion: part);
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('The payment was not saved. Try again.')),
        );
      }
      return;
    }
    if (!mounted) return;
    setState(() {
      _items.clear();
      _amount.clear();
    });
    final left = sale.order.balance;
    if (left.isZero) {
      await showDialog<void>(
        context: context,
        builder: (_) => SaleDoneDialog(sale: sale, actionLabel: 'Done'),
      );
      if (mounted) Navigator.of(context).pop();
      return;
    }
    final change = sale.payment?.change ?? Money.zero;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          [
            'Part paid.',
            if (!change.isZero) 'Change ${change.format()}.',
            '${left.format()} left.',
          ].join(' '),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(orderDetailProvider(widget.orderId));
    return NahumPage(
      appBar: AppBar(
        title: Text(
          detail.value == null
              ? 'Split the bill'
              : 'Split order #${detail.value!.order.number}',
        ),
      ),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => LoadProblem(
          'Could not load the order.',
          error: e,
          stack: s,
          onRetry: () => ref.invalidate(orderDetailProvider(widget.orderId)),
        ),
        data: (d) => d == null
            ? const Center(child: Text('This order no longer exists.'))
            : _body(context, d.order),
      ),
    );
  }

  Widget _body(BuildContext context, Order order) {
    final text = Theme.of(context).textTheme;
    final part = _part(order);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.all(NahumSpace.lg),
          children: [
            Row(
              children: [
                Expanded(child: Text('Total', style: text.titleMedium)),
                Text(order.total.format(), style: text.titleMedium!.tabular),
              ],
            ),
            if (order.paid > Money.zero)
              Row(
                children: [
                  Expanded(child: Text('Paid', style: text.bodyLarge)),
                  Text(order.paid.format(), style: text.bodyLarge!.tabular),
                ],
              ),
            Row(
              children: [
                Expanded(child: Text('Left to pay', style: text.titleLarge)),
                Text(
                  order.balance.format(),
                  style: text.headlineSmall!.tabular,
                ),
              ],
            ),
            for (final p in order.payments)
              Text(
                '${formatTime(p.at)}  ·  ${p.method.name}  ·  ${p.amount.format()}',
                style: text.bodySmall,
              ),
            const SizedBox(height: NahumSpace.lg),
            SegmentedButton<_Way>(
              segments: const [
                ButtonSegment(value: _Way.equally, label: Text('Equally')),
                ButtonSegment(value: _Way.items, label: Text('By item')),
                ButtonSegment(value: _Way.amount, label: Text('Amount')),
              ],
              selected: {_way},
              showSelectedIcon: false,
              onSelectionChanged: (v) => setState(() => _way = v.first),
            ),
            const SizedBox(height: NahumSpace.md),
            ...switch (_way) {
              _Way.equally => _equally(context, order),
              _Way.items => _byItem(context, order),
              _Way.amount => _byAmount(context),
            },
            const SizedBox(height: NahumSpace.lg),
            FilledButton(
              onPressed: part == null ? null : () => _pay(order, part),
              child: Text(
                part == null
                    ? 'Choose this part'
                    : 'Pay this part  ·  ${part.format()}',
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _equally(BuildContext context, Order order) {
    final text = Theme.of(context).textTheme;
    final shares = splitEqually(order.total, _people);
    return [
      Row(
        children: [
          Expanded(child: Text('People', style: text.bodyLarge)),
          IconButton.outlined(
            tooltip: 'Fewer people',
            onPressed: _people > 2 ? () => setState(() => _people--) : null,
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: 48,
            child: Text(
              '$_people',
              textAlign: TextAlign.center,
              style: text.titleLarge,
            ),
          ),
          IconButton.outlined(
            tooltip: 'More people',
            onPressed: () => setState(() => _people++),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      Text(
        shares.first == shares.last
            ? 'Each pays ${shares.first.format()}'
            : 'Each pays ${shares.last.format()} '
                  '(the first ${shares.where((s) => s == shares.first).length} '
                  'pay ${shares.first.format()})',
        style: text.bodyLarge,
      ),
    ];
  }

  List<Widget> _byItem(BuildContext context, Order order) => [
    for (final (i, line) in order.lines.indexed)
      CheckboxListTile(
        value: _items.contains(i),
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text('${line.quantity}× ${line.item.name}'),
        subtitle: Text(line.variant.name),
        secondary: Text(itemsShare(order, [i]).format()),
        onChanged: (v) => setState(() {
          if (v ?? false) {
            _items.add(i);
          } else {
            _items.remove(i);
          }
        }),
      ),
  ];

  List<Widget> _byAmount(BuildContext context) => [
    TextField(
      controller: _amount,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      decoration: const InputDecoration(
        labelText: 'Amount for this part',
        prefixText: '₱ ',
      ),
      onChanged: (_) => setState(() {}),
    ),
  ];
}
