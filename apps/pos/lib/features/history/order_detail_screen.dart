import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../data/providers.dart';
import '../day/day_providers.dart';
import '../payments/payment_photos_screen.dart';
import '../receipt/receipt_helper_screen.dart';
import '../register/checkout.dart';
import '../register/resume.dart';
import '../register/widgets/cart_panel.dart' show discountCodes;
import '../register/widgets/pay_sheet.dart';
import '../register/widgets/sale_done_dialog.dart';
import '../staff/staff_providers.dart';
import 'history_providers.dart';
import 'order_actions.dart';
import 'history_screen.dart';
import '../../common/problem.dart';
import '../../data/problem_log.dart';

/// One order: what was ordered, how it was paid, and its receipt photos.
class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(orderDetailProvider(orderId));
    return Scaffold(
      appBar: AppBar(
        title: Text(
          detail.value == null
              ? 'Order'
              : 'Order #${detail.value!.order.number}',
        ),
      ),
      body: detail.when(
        data: (d) => d == null
            ? const Center(child: Text('This order no longer exists.'))
            : _Detail(detail: d),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => LoadProblem(
          'Could not load the order.',
          error: e,
          stack: s,
          onRetry: () => ref.invalidate(orderDetailProvider(orderId)),
        ),
      ),
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.detail});

  final OrderDetail detail;

  Future<void> _settle(BuildContext context, WidgetRef ref) async {
    final order = detail.order;
    final result = await showPaySheet(
      context,
      due: order.balance,
      customerId: order.customerId,
    );
    if (result == null || !context.mounted) return;
    try {
      final sale = await ref.read(checkoutProvider).settle(order, result);
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => SaleDoneDialog(sale: sale, actionLabel: 'Done'),
      );
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('The payment was not saved. Try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = detail.order;
    final text = Theme.of(context).textTheme;
    final bill = order.bill;
    final staff = ref.watch(allStaffProvider).value ?? const [];
    String nameOf(String id) =>
        staff.where((s) => s.id == id).firstOrNull?.name ?? 'someone';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(NahumSpace.md),
          children: [
            Text(
              [
                '${formatDay(order.createdAt)}, ${formatTime(order.createdAt)}',
                ?order.customerName,
                order.typeLabel,
              ].join('  ·  '),
              style: text.bodyLarge,
            ),
            Text(orderStatusLabel(order), style: text.titleMedium),
            if (order.voidReason != null)
              Text('Reason: ${order.voidReason}', style: text.bodyMedium),
            Card(
              margin: const EdgeInsets.only(top: NahumSpace.md),
              child: Padding(
                padding: const EdgeInsets.all(NahumSpace.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final line in order.lines) _LineRow(line: line),
                    const Divider(),
                    if (order.discount != null) ...[
                      _Amount('Subtotal', order.subtotal),
                      _Amount(
                        'Discount: ${discountCodes(order.discount!)}',
                        order.subtotal - order.total,
                      ),
                    ],
                    _Amount('Total', order.total, strong: true),
                    if (order.vatStatus == VatStatus.vatRegistered)
                      _Amount('VAT included', bill.vatAmount),
                    if (order.discount case final StatutoryDiscount d)
                      for (final h in d.holders)
                        Text(
                          '${h.type.code} ID No. ${h.idNumber}  ·  ${h.name}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    if (order.refunds.isNotEmpty) ...[
                      _Amount('Given back', order.refunded),
                      _Amount('Kept', order.netPaid, strong: true),
                    ],
                    if (order.paid > Money.zero &&
                        order.balance > Money.zero) ...[
                      _Amount('Paid so far', order.paid),
                      _Amount('Still owed', order.balance, strong: true),
                    ],
                  ],
                ),
              ),
            ),
            if (order.balance > Money.zero) ...[
              const SizedBox(height: NahumSpace.md),
              FilledButton(
                onPressed: () => _settle(context, ref),
                child: Text('Pay  ·  ${order.balance.format()}'),
              ),
              const SizedBox(height: NahumSpace.sm),
              Row(
                children: [
                  if (order.payments.isEmpty) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => addItemsTo(context, ref, order),
                        icon: const Icon(Icons.add),
                        label: const Text('Add items'),
                      ),
                    ),
                    const SizedBox(width: NahumSpace.sm),
                  ],
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => openSplitBill(context, order),
                      icon: const Icon(Icons.call_split),
                      label: const Text('Split the bill'),
                    ),
                  ),
                ],
              ),
            ],
            if (order.payments.isNotEmpty) ...[
              const SizedBox(height: NahumSpace.sm),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ReceiptHelperScreen(orderId: order.id),
                  ),
                ),
                icon: const Icon(Icons.edit_note),
                label: Text(
                  detail.receiptNumber == null
                      ? 'Write the receipt'
                      : 'Receipt No. ${detail.receiptNumber}',
                ),
              ),
              const SizedBox(height: NahumSpace.lg),
              Text('Payments', style: text.titleLarge),
              for (final p in order.payments)
                _PaymentCard(
                  payment: p,
                  photos: [
                    for (final ph in detail.photos)
                      if (ph.paymentId == p.id) ph,
                  ],
                ),
            ],
            if (order.refunds.isNotEmpty) ...[
              const SizedBox(height: NahumSpace.lg),
              Text('Refunds', style: text.titleLarge),
              for (final r in order.refunds)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.undo),
                    title: Text('${r.amount.format()} by ${r.method.name}'),
                    subtitle: Text(
                      [
                        formatTime(r.at),
                        r.reason,
                        if (r.staffId != null) nameOf(r.staffId!),
                      ].join('  ·  '),
                    ),
                  ),
                ),
            ],
            if (!order.isVoided) ...[
              const SizedBox(height: NahumSpace.lg),
              Row(
                children: [
                  if (refundable(order).isNotEmpty) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => refundFlow(context, ref, order),
                        icon: const Icon(Icons.undo),
                        label: const Text('Refund'),
                      ),
                    ),
                    const SizedBox(width: NahumSpace.sm),
                  ],
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: () => voidOrderFlow(context, ref, order),
                      icon: const Icon(Icons.block),
                      label: const Text('Void order'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount(this.label, this.amount, {this.strong = false});

  final String label;
  final Money amount;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final style = strong ? text.titleMedium! : text.bodyMedium!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NahumSpace.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(amount.format(), style: style.tabular),
        ],
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.line});

  final OrderLine line;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final details = [
      line.variant.name,
      for (final m in line.modifiers) m.name,
      if (line.note != null) '“${line.note}”',
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NahumSpace.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 36,
            child: Text('${line.quantity}×', style: text.titleSmall),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.item.name, style: text.titleSmall),
                Text(details, style: text.bodySmall),
              ],
            ),
          ),
          Text(line.total.format(), style: text.bodyMedium!.tabular),
        ],
      ),
    );
  }
}

class _PaymentCard extends ConsumerStatefulWidget {
  const _PaymentCard({required this.payment, required this.photos});

  final Payment payment;
  final List<PaymentPhotoEntry> photos;

  @override
  ConsumerState<_PaymentCard> createState() => _PaymentCardState();
}

class _PaymentCardState extends ConsumerState<_PaymentCard> {
  bool _busy = false;

  Future<void> _addPhoto() async {
    setState(() => _busy = true);
    try {
      final bytes = await ref.read(receiptCameraProvider).take();
      if (bytes == null) return;
      final ok = await ref
          .read(checkoutProvider)
          .addPhoto(widget.payment.id, bytes);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('The photo could not be kept.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the camera.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _markChecked() async {
    await ref.read(dayActionsProvider).markChecked(widget.payment.id);
    ref.invalidate(orderDetailProvider(widget.payment.orderId));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.payment;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final online = p.method.kind.hasReference;
    final usesCamera = ref.watch(receiptCameraProvider).usesCamera;

    return Card(
      margin: const EdgeInsets.only(top: NahumSpace.sm),
      child: Padding(
        padding: const EdgeInsets.all(NahumSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${p.amount.format()} by ${p.method.name}',
                    style: text.titleMedium!.tabular,
                  ),
                ),
                Text(formatTime(p.at), style: text.bodySmall),
              ],
            ),
            Text(
              [
                if (!p.change.isZero)
                  '${p.tendered.format()} given, ${p.change.format()} change',
                if (p.reference != null) 'Ref ${p.reference}',
              ].join('  ·  '),
              style: text.bodySmall,
            ),
            if (online) ...[
              const SizedBox(height: NahumSpace.sm),
              if (p.verified)
                Row(
                  children: [
                    Icon(Icons.check_circle, size: 18, color: scheme.secondary),
                    const SizedBox(width: NahumSpace.xs),
                    Text('Checked in the ${p.method.name} app'),
                  ],
                )
              else
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _markChecked,
                    icon: const Icon(Icons.check),
                    label: Text('Found it in the ${p.method.name} app'),
                  ),
                ),
              const SizedBox(height: NahumSpace.sm),
              Wrap(
                spacing: NahumSpace.sm,
                runSpacing: NahumSpace.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final photo in widget.photos) _Thumb(entry: photo),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _addPhoto,
                    icon: Icon(
                      usesCamera
                          ? Icons.photo_camera_outlined
                          : Icons.image_outlined,
                    ),
                    label: Text(
                      widget.photos.isEmpty
                          ? 'Add receipt photo'
                          : 'Add another',
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Thumb extends ConsumerWidget {
  const _Thumb({required this.entry});

  final PaymentPhotoEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = ref.watch(photoStoreProvider).fileFor(entry.fileName);
    return Semantics(
      button: true,
      label: 'Receipt photo',
      child: Pressable(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => PaymentPhotoViewer(entry: entry),
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.all(NahumRadius.small),
          child: Image.file(
            file,
            width: 64,
            height: 64,
            fit: BoxFit.cover,
            cacheWidth: 192,
            errorBuilder: (context, _, _) => SizedBox.square(
              dimension: 64,
              child: ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.receipt_long_outlined),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
