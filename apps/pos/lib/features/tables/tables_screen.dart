import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/providers.dart';
import '../history/history_screen.dart' show orderStatusLabel;
import '../history/order_detail_screen.dart';
import '../register/cart.dart';
import '../staff/staff_providers.dart';
import 'floor_plan_screen.dart';
import 'table_providers.dart';
import '../../common/problem.dart';
import '../../data/problem_log.dart';

/// The floor plan: who is seated where, for how long, and what they owe.
class TablesScreen extends ConsumerStatefulWidget {
  const TablesScreen({super.key});

  @override
  ConsumerState<TablesScreen> createState() => _TablesScreenState();
}

class _TablesScreenState extends ConsumerState<TablesScreen> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statuses = ref.watch(tableStatusesProvider);
    final canEdit = ref.watch(currentStaffProvider)?.role.canSeeMoney ?? false;
    final now = ref.watch(clockProvider)();
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tables'),
        actions: [
          if (canEdit)
            IconButton(
              tooltip: 'Edit the floor plan',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FloorPlanScreen(),
                ),
              ),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: statuses.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => LoadProblem(
          'Could not load the tables.',
          error: e,
          stack: s,
          onRetry: () => ref.invalidate(tableStatusesProvider),
        ),
        data: (all) {
          if (all.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(NahumSpace.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      canEdit
                          ? 'No tables yet. Add them to the floor plan.'
                          : 'No tables yet. Ask the owner or a manager '
                                'to set up the floor plan.',
                      textAlign: TextAlign.center,
                      style: text.bodyLarge,
                    ),
                    if (canEdit) ...[
                      const SizedBox(height: NahumSpace.md),
                      FilledButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const FloorPlanScreen(),
                          ),
                        ),
                        child: const Text('Set up the floor plan'),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }
          final seated = all.where((s) => !s.isFree).length;
          return ListView(
            padding: const EdgeInsets.all(NahumSpace.md),
            children: [
              Text(
                '$seated of ${all.length} tables seated',
                style: text.titleMedium,
              ),
              for (final area in TableArea.values)
                if (all.any((s) => s.table.area == area)) ...[
                  const SizedBox(height: NahumSpace.lg),
                  Text(area.label, style: text.titleLarge),
                  const SizedBox(height: NahumSpace.sm),
                  Wrap(
                    spacing: NahumSpace.sm,
                    runSpacing: NahumSpace.sm,
                    children: [
                      for (final s in all)
                        if (s.table.area == area)
                          _TableTile(
                            status: s,
                            now: now,
                            onTap: () => s.isFree
                                ? _seat(context, s)
                                : _open(context, s),
                          ),
                    ],
                  ),
                ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _seat(BuildContext context, TableStatus s) async {
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Seat guests at ${s.table.name}?'),
        content: Text(
          [
            '${s.table.seats} seats.',
            if (s.table.minimumSpend != null)
              'Minimum spend ${s.table.minimumSpend!.format()}.',
          ].join(' '),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Seat and take the order'),
          ),
        ],
      ),
    );
    if (go != true || !context.mounted) return;
    try {
      await ref.read(tableActionsProvider).seat(s.table);
    } catch (e) {
      if (context.mounted) _failed(context, e);
      return;
    }
    if (!context.mounted) return;
    _takeOrder(context, s.table);
  }

  void _takeOrder(BuildContext context, CafeTable table) {
    ref.read(cartProvider.notifier).startForTable(table.id);
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _open(BuildContext context, TableStatus s) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        constraints: const BoxConstraints(maxWidth: 600),
        builder: (sheet) => _TableSheet(
          status: s,
          onTakeOrder: () {
            Navigator.pop(sheet);
            _takeOrder(context, s.table);
          },
        ),
      );
}

void _failed(BuildContext context, Object e) {
  ProblemLog.add(e);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(e is StateError ? e.message : 'Not saved. Try again.'),
    ),
  );
}

class _TableTile extends StatelessWidget {
  const _TableTile({
    required this.status,
    required this.now,
    required this.onTap,
  });

  final TableStatus status;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final s = status;
    final free = s.isFree;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: 168,
        maxWidth: 168,
        minHeight: 112,
      ),
      child: Material(
        color: free ? scheme.surfaceContainerLow : scheme.primaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(NahumRadius.small),
          side: BorderSide(color: free ? scheme.outline : scheme.primary),
        ),
        child: InkWell(
          borderRadius: const BorderRadius.all(NahumRadius.small),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(NahumSpace.sm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.table.name,
                  style: text.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (free)
                  Text('Free  ·  ${s.table.seats} seats', style: text.bodySmall)
                else ...[
                  Text(
                    formatSeated(s.session!.seatedFor(now)),
                    style: text.titleMedium,
                  ),
                  Text(
                    s.spent.isZero
                        ? 'No order yet'
                        : 'Spent ${s.spent.format()}',
                    style: text.bodySmall,
                  ),
                  if (!s.unpaid.isZero)
                    Text(
                      '${s.unpaid.format()} unpaid',
                      style: text.bodySmall!.copyWith(color: scheme.error),
                    )
                  else if (!s.belowMinimum.isZero)
                    Text(
                      '${s.belowMinimum.format()} to minimum',
                      style: text.bodySmall!.copyWith(
                        color: NahumColors.orangeText,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A seated table: its orders and what can be done with them.
class _TableSheet extends ConsumerWidget {
  const _TableSheet({required this.status, required this.onTakeOrder});

  final TableStatus status;
  final VoidCallback onTakeOrder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final s = status;
    final combinable = [
      for (final o in s.orders)
        if (o.payments.isEmpty && o.discount == null) o,
    ];
    final actions = ref.read(tableActionsProvider);
    final min = s.table.minimumSpend;

    return Padding(
      padding: const EdgeInsets.all(NahumSpace.lg),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.table.name, style: text.headlineSmall),
            Text(
              [
                'Seated ${formatSeated(s.session!.seatedFor(ref.read(clockProvider)()))}',
                'spent ${s.spent.format()}',
                if (min != null) 'minimum ${min.format()}',
              ].join('  ·  '),
              style: text.bodyLarge,
            ),
            const SizedBox(height: NahumSpace.md),
            if (s.orders.isEmpty)
              Text('No orders yet.', style: text.bodyLarge)
            else
              for (final o in s.orders)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    o.customerName == null
                        ? 'Order #${o.number}'
                        : 'Order #${o.number}  ·  ${o.customerName}',
                  ),
                  subtitle: Text(orderStatusLabel(o)),
                  trailing: Text(o.total.format(), style: text.titleMedium),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => OrderDetailScreen(orderId: o.id),
                      ),
                    );
                  },
                ),
            const SizedBox(height: NahumSpace.md),
            FilledButton.icon(
              onPressed: onTakeOrder,
              icon: const Icon(Icons.add),
              label: const Text('Take another order'),
            ),
            if (combinable.length >= 2) ...[
              const SizedBox(height: NahumSpace.sm),
              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    final kept = await actions.combine(combinable);
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${combinable.length} orders are now one bill, '
                            '#${kept.number}.',
                          ),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) _failed(context, e);
                  }
                },
                icon: const Icon(Icons.merge),
                label: Text('Combine ${combinable.length} unpaid orders'),
              ),
            ],
            const SizedBox(height: NahumSpace.sm),
            OutlinedButton.icon(
              onPressed: () => _move(context, ref),
              icon: const Icon(Icons.swap_horiz),
              label: const Text('Move to another table'),
            ),
            const SizedBox(height: NahumSpace.sm),
            OutlinedButton.icon(
              onPressed: s.settled
                  ? () async {
                      try {
                        await actions.clear(s);
                        if (context.mounted) Navigator.pop(context);
                      } catch (e) {
                        if (context.mounted) _failed(context, e);
                      }
                    }
                  : null,
              icon: const Icon(Icons.cleaning_services_outlined),
              label: Text(
                s.settled
                    ? 'Guests left: clear the table'
                    : 'Clear the table (${s.unpaid.format()} unpaid)',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _move(BuildContext context, WidgetRef ref) async {
    final all = await ref.read(tableStatusesProvider.future);
    final free = [
      for (final t in all)
        if (t.isFree) t.table,
    ];
    if (!context.mounted) return;
    if (free.isEmpty) {
      _failed(context, StateError('Every other table is taken'));
      return;
    }
    final to = await showDialog<CafeTable>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Move ${status.table.name} to'),
        children: [
          for (final t in free)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, t),
              child: Text('${t.name}  ·  ${t.area.label}  ·  ${t.seats} seats'),
            ),
        ],
      ),
    );
    if (to == null || !context.mounted) return;
    try {
      await ref.read(tableActionsProvider).move(status, to);
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      if (context.mounted) _failed(context, e);
    }
  }
}
