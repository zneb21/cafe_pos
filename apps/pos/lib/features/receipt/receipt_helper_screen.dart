import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../settings/settings_providers.dart';
import '../../data/providers.dart';
import '../history/history_providers.dart';
import '../../common/problem.dart';

/// What the helper needs: the order, its booklet number if written, and
/// the last number written on any order.
final class ReceiptInfo {
  const ReceiptInfo({required this.order, this.number, this.lastNumber});

  final Order order;
  final String? number;
  final String? lastNumber;
}

final receiptInfoProvider = FutureProvider.family<ReceiptInfo?, String>((
  ref,
  orderId,
) async {
  final db = ref.watch(databaseProvider);
  final order = await db.order(orderId);
  if (order == null) return null;
  return ReceiptInfo(
    order: order,
    number: await db.receiptNumberOf(orderId),
    lastNumber: await db.lastReceiptNumber(),
  );
});

/// Shows exactly what to copy into the handwritten receipt booklet, and
/// records the booklet number used.
class ReceiptHelperScreen extends ConsumerWidget {
  const ReceiptHelperScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(receiptInfoProvider(orderId));
    return Scaffold(
      appBar: AppBar(title: const Text('Write the receipt')),
      body: info.when(
        data: (i) => i == null
            ? const Center(child: Text('This order no longer exists.'))
            : _Helper(info: i),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => LoadProblem(
          'Could not load the order.',
          error: e,
          stack: s,
          onRetry: () => ref.invalidate(receiptInfoProvider(orderId)),
        ),
      ),
    );
  }
}

class _Helper extends StatelessWidget {
  const _Helper({required this.info});

  final ReceiptInfo info;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(NahumSpace.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ReceiptCard(order: info.order),
              const SizedBox(height: NahumSpace.lg),
              _BookletNumber(info: info),
            ],
          ),
        ),
      ),
    );
  }
}

/// The receipt, laid out in the order it is written in the booklet.
class _ReceiptCard extends ConsumerWidget {
  const _ReceiptCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cafe = ref.watch(cafeSettingsProvider).value;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final bill = order.bill;
    final discount = order.discount;
    final d = order.createdAt;

    Widget row(String label, Money amount, {bool strong = false}) {
      final style = strong ? text.titleMedium! : text.bodyLarge!;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Expanded(child: Text(label, style: style)),
            Text(amount.format(), style: style.tabular),
          ],
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border.all(color: scheme.outline),
        borderRadius: const BorderRadius.all(NahumRadius.card),
        boxShadow: NahumShadows.soft,
      ),
      child: Padding(
        padding: const EdgeInsets.all(NahumSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (cafe != null) ...[
              Text(cafe.name, style: text.titleMedium),
              Text(cafe.address, style: text.bodyMedium),
              if (cafe.tin != null)
                Text(
                  '${cafe.vatStatus == VatStatus.vatRegistered ? 'VAT Reg. ' : 'Non-VAT Reg. '}'
                  'TIN ${cafe.tin}',
                  style: text.bodyMedium,
                ),
              const SizedBox(height: NahumSpace.sm),
            ],
            Text('Date: ${formatDay(d)}, ${d.year}', style: text.bodyLarge),
            if (order.customerName != null)
              Text('Sold to: ${order.customerName}', style: text.bodyLarge),
            const SizedBox(height: NahumSpace.md),
            Row(
              children: [
                SizedBox(width: 40, child: Text('Qty', style: text.labelLarge)),
                Expanded(child: Text('Item', style: text.labelLarge)),
                Text('Amount', style: text.labelLarge),
              ],
            ),
            const Divider(),
            for (final line in order.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 40,
                      child: Text('${line.quantity}', style: text.bodyLarge),
                    ),
                    Expanded(
                      child: Text(
                        [
                          line.item.name,
                          if (line.item.variants.length > 1 ||
                              line.variant.name != 'Regular')
                            line.variant.name,
                          for (final m in line.modifiers) '+ ${m.name}',
                        ].join(' '),
                        style: text.bodyLarge,
                      ),
                    ),
                    Text(line.total.format(), style: text.bodyLarge!.tabular),
                  ],
                ),
              ),
            const Divider(),
            if (discount != null) ...[
              row('Total sales', bill.grossSales),
              if (!bill.vatExemption.isZero)
                row('Less: VAT exemption', bill.vatExemption),
              if (!bill.specialDiscount.isZero)
                row('Less: 20% discount', bill.specialDiscount),
              if (!bill.vatOnDiscount.isZero)
                row('Less: VAT on the discount', bill.vatOnDiscount),
              if (discount is ManualDiscount)
                row(
                  'Less: ${discount.kind.label.toLowerCase()} discount',
                  bill.otherDiscount,
                ),
              const SizedBox(height: NahumSpace.sm),
            ],
            if (order.vatStatus == VatStatus.vatRegistered) ...[
              row('VATable sales', bill.vatableSales),
              row('VAT (12%)', bill.vatAmount),
            ],
            if (!bill.vatExemptSales.isZero)
              row('VAT-exempt sales', bill.vatExemptSales),
            row('Total amount due', bill.amountDue, strong: true),
            if (discount is StatutoryDiscount) ...[
              const SizedBox(height: NahumSpace.sm),
              for (final h in discount.holders)
                Text(
                  '${h.type.code} ID No. ${h.idNumber}  ·  ${h.name}',
                  style: text.bodyLarge,
                ),
            ],
            if (discount is ManualDiscount)
              Text('Reason: ${discount.reason}', style: text.bodyMedium),
            if (order.payments.isNotEmpty) ...[
              const SizedBox(height: NahumSpace.sm),
              for (final p in order.payments) ...[
                row(
                  p.method.kind == PaymentKind.cash
                      ? 'Cash received'
                      : 'Paid by ${p.method.name}',
                  p.tendered,
                ),
                if (!p.change.isZero) row('Change', p.change),
              ],
            ],
            if (order.balance > Money.zero)
              row('Still owed', order.balance, strong: true),
          ],
        ),
      ),
    );
  }
}

class _BookletNumber extends ConsumerStatefulWidget {
  const _BookletNumber({required this.info});

  final ReceiptInfo info;

  @override
  ConsumerState<_BookletNumber> createState() => _BookletNumberState();
}

class _BookletNumberState extends ConsumerState<_BookletNumber> {
  late final _field = TextEditingController(
    text: widget.info.number ?? nextReceiptNumber(widget.info.lastNumber) ?? '',
  );
  List<int> _duplicates = const [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _checkDuplicates();
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  Future<void> _checkDuplicates() async {
    final number = _field.text.trim();
    final found = number.isEmpty
        ? const <int>[]
        : await ref
              .read(databaseProvider)
              .ordersUsingReceiptNumber(
                number,
                exceptOrderId: widget.info.order.id,
              );
    if (mounted && _field.text.trim() == number) {
      setState(() => _duplicates = found);
    }
  }

  Future<void> _save() async {
    final number = _field.text.trim();
    if (number.isEmpty || _saving) return;
    setState(() => _saving = true);
    await ref
        .read(databaseProvider)
        .setReceiptNumber(
          widget.info.order.id,
          number,
          at: ref.read(clockProvider)(),
        );
    ref.invalidate(receiptInfoProvider(widget.info.order.id));
    ref.invalidate(orderDetailProvider(widget.info.order.id));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Receipt No. $number saved.')));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final number = _field.text.trim();
    final last = widget.info.lastNumber;
    final isNew = widget.info.number == null;
    final skipped = isNew && last != null && number.isNotEmpty
        ? skippedReceiptNumbers(last, number)
        : 0;

    final warnings = [
      if (_duplicates.isNotEmpty)
        'No. $number is already used on order '
            '${_duplicates.map((n) => '#$n').join(', ')}.',
      if (skipped > 0)
        'This skips ${skipped == 1 ? '1 number' : '$skipped numbers'} after '
            '$last. Mark the skipped ones as cancelled in the booklet.',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _field,
          style: text.headlineSmall!.tabular,
          decoration: InputDecoration(
            labelText: 'Booklet receipt number',
            helperText: last == null
                ? 'Type the number printed on the receipt.'
                : 'The last one written was $last.',
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) {
            setState(() {});
            _checkDuplicates();
          },
          onSubmitted: (_) => _save(),
        ),
        for (final w in warnings)
          Padding(
            padding: const EdgeInsets.only(top: NahumSpace.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, color: scheme.error),
                const SizedBox(width: NahumSpace.sm),
                Expanded(child: Text(w, style: text.bodyMedium)),
              ],
            ),
          ),
        const SizedBox(height: NahumSpace.md),
        FilledButton(
          onPressed: number.isEmpty || _saving ? null : _save,
          child: Text(isNew ? 'Written, save the number' : 'Save the number'),
        ),
      ],
    );
  }
}
