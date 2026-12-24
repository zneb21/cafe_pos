import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../data/providers.dart';
import '../day/day_providers.dart';
import 'payment_photos.dart';
import '../../common/problem.dart';

/// Every receipt photo in one place, newest first.
class PaymentPhotosScreen extends ConsumerWidget {
  const PaymentPhotosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(paymentPhotosProvider);
    final filter = ref.watch(photoFilterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Payment photos')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Filters(),
          Expanded(
            child: photos.when(
              data: (list) => list.isEmpty
                  ? _EmptyGallery(filtered: filter.methodId != null)
                  : _PhotoGrid(entries: list, showDate: filter.day == null),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => LoadProblem(
                'Could not load the photos.',
                error: e,
                stack: s,
                onRetry: () => ref.invalidate(paymentPhotosProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Filters extends ConsumerWidget {
  const _Filters();

  Future<void> _pickDay(BuildContext context, WidgetRef ref) async {
    final now = ref.read(clockProvider)();
    final current = ref.read(photoFilterProvider).day;
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(2024),
      lastDate: now,
    );
    if (picked != null) {
      ref.read(photoFilterProvider.notifier).setDay(picked);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(photoFilterProvider);
    final notifier = ref.read(photoFilterProvider.notifier);
    final db = ref.watch(databaseProvider);
    final today = db.businessDay.dateOf(ref.watch(clockProvider)());
    final isToday = filter.day == today;
    final online = [
      for (final m in PaymentMethod.defaults)
        if (m.kind != PaymentKind.cash) m,
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        NahumSpace.md,
        NahumSpace.sm,
        NahumSpace.md,
        NahumSpace.sm,
      ),
      child: Wrap(
        spacing: NahumSpace.sm,
        runSpacing: NahumSpace.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ChoiceChip(
            label: const Text('Today'),
            selected: isToday,
            showCheckmark: false,
            onSelected: (_) => notifier.setDay(today),
          ),
          ChoiceChip(
            label: const Text('All days'),
            selected: filter.day == null,
            showCheckmark: false,
            onSelected: (_) => notifier.setDay(null),
          ),
          ChoiceChip(
            avatar: const Icon(Icons.calendar_today_outlined, size: 18),
            label: Text(
              filter.day != null && !isToday
                  ? formatDay(filter.day!)
                  : 'Pick a day',
            ),
            selected: filter.day != null && !isToday,
            showCheckmark: false,
            onSelected: (_) => _pickDay(context, ref),
          ),
          const SizedBox(width: NahumSpace.md),
          ChoiceChip(
            label: const Text('All methods'),
            selected: filter.methodId == null,
            showCheckmark: false,
            onSelected: (_) => notifier.setMethod(null),
          ),
          for (final m in online)
            ChoiceChip(
              label: Text(m.name),
              selected: filter.methodId == m.id,
              showCheckmark: false,
              onSelected: (_) => notifier.setMethod(m.id),
            ),
        ],
      ),
    );
  }
}

class _EmptyGallery extends StatelessWidget {
  const _EmptyGallery({required this.filtered});

  final bool filtered;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(NahumSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 48,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: NahumSpace.md),
            Text('No payment photos here', style: text.titleLarge),
            const SizedBox(height: NahumSpace.sm),
            Text(
              filtered
                  ? 'Try another method or day.'
                  : 'When a customer pays online, tap "Take receipt photo" '
                        'on the payment screen.',
              style: text.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid({required this.entries, required this.showDate});

  final List<PaymentPhotoEntry> entries;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(NahumSpace.md),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        mainAxisSpacing: NahumSpace.md,
        crossAxisSpacing: NahumSpace.md,
        childAspectRatio: 0.72,
      ),
      itemCount: entries.length,
      itemBuilder: (context, i) =>
          _PhotoTile(entry: entries[i], showDate: showDate),
    );
  }
}

class _PhotoTile extends ConsumerWidget {
  const _PhotoTile({required this.entry, required this.showDate});

  final PaymentPhotoEntry entry;
  final bool showDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final when = showDate
        ? '${formatDay(entry.paidAt)}, ${formatTime(entry.paidAt)}'
        : formatTime(entry.paidAt);

    return Semantics(
      button: true,
      label:
          'Order ${entry.orderNumber}, ${entry.amount.format()} by '
          '${entry.methodName}, $when',
      child: Pressable(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => PaymentPhotoViewer(entry: entry),
          ),
        ),
        child: Card(
          clipBehavior: Clip.antiAlias,
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ExcludeSemantics(
                  child: Hero(
                    tag: 'payment-photo-${entry.id}',
                    child: _ReceiptImage(
                      fileName: entry.fileName,
                      cacheWidth: 480,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(NahumSpace.sm),
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '#${entry.orderNumber}  ·  '
                              '${entry.amount.format()}',
                              style: text.titleSmall!.tabular,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (entry.verified)
                            Icon(
                              Icons.check_circle,
                              size: 18,
                              color: scheme.secondary,
                            ),
                        ],
                      ),
                      Text(
                        '${entry.methodName}  ·  $when',
                        style: text.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One receipt photo, full screen, with its payment.
class PaymentPhotoViewer extends ConsumerStatefulWidget {
  const PaymentPhotoViewer({super.key, required this.entry});

  final PaymentPhotoEntry entry;

  @override
  ConsumerState<PaymentPhotoViewer> createState() => _PaymentPhotoViewerState();
}

class _PaymentPhotoViewerState extends ConsumerState<PaymentPhotoViewer> {
  late bool _verified = widget.entry.verified;

  Future<void> _markChecked() async {
    await ref
        .read(databaseProvider)
        .markPaymentVerified(widget.entry.paymentId);
    ref.invalidate(paymentPhotosProvider);
    ref.invalidate(uncheckedPaymentsProvider);
    ref.invalidate(dayMoneyProvider);
    if (mounted) setState(() => _verified = true);
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('Order #${e.orderNumber}'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: InteractiveViewer(
              maxScale: 5,
              child: Hero(
                tag: 'payment-photo-${e.id}',
                child: _ReceiptImage(fileName: e.fileName, fit: BoxFit.contain),
              ),
            ),
          ),
          Material(
            color: scheme.surface,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(NahumSpace.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${e.amount.format()} by ${e.methodName}',
                      style: text.headlineSmall!.tabular,
                    ),
                    const SizedBox(height: NahumSpace.xs),
                    Text(
                      [
                        '${formatDay(e.paidAt)}, ${formatTime(e.paidAt)}',
                        if (e.customerName != null) e.customerName!,
                        if (e.reference != null) 'Ref ${e.reference}',
                      ].join('  ·  '),
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: NahumSpace.md),
                    if (_verified)
                      Row(
                        children: [
                          Icon(Icons.check_circle, color: scheme.secondary),
                          const SizedBox(width: NahumSpace.sm),
                          Text(
                            'Checked in the ${e.methodName} app',
                            style: text.titleMedium,
                          ),
                        ],
                      )
                    else
                      FilledButton.icon(
                        onPressed: _markChecked,
                        icon: const Icon(Icons.check),
                        label: Text('Found it in the ${e.methodName} app'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptImage extends ConsumerWidget {
  const _ReceiptImage({
    required this.fileName,
    this.fit = BoxFit.cover,
    this.cacheWidth,
  });

  final String fileName;
  final BoxFit fit;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = ref.watch(photoStoreProvider).fileFor(fileName);
    return Image.file(
      file,
      fit: fit,
      cacheWidth: cacheWidth,
      errorBuilder: (context, _, _) => ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: const Center(child: Icon(Icons.broken_image_outlined)),
      ),
    );
  }
}
