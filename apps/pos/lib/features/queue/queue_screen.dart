import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/device_prefs.dart';
import '../../data/providers.dart';
import '../shell/counter_navigator.dart';
import 'queue_providers.dart';
import '../../common/problem.dart';

/// Screens at least this wide can keep the queue beside the menu.
const double queueDockWidth = 1000;

/// The making queue: New → Making → Ready, with how long each has waited.
class QueueScreen extends ConsumerStatefulWidget {
  const QueueScreen({super.key});

  @override
  ConsumerState<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends ConsumerState<QueueScreen> {
  late final Timer _tick;
  PrepStage _tab = PrepStage.queued;

  @override
  void initState() {
    super.initState();
    // Waiting times count up while the screen is open.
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
    final queue = ref.watch(prepQueueProvider);
    final station = ref.watch(queueStationProvider);
    final now = ref.watch(clockProvider)();

    return NahumPage(
      appBar: AppBar(
        title: const Text('Orders queue'),
        actions: [
          if (MediaQuery.sizeOf(context).width >= queueDockWidth)
            BarAction(
              onPressed: () {
                ref.read(queueDockedProvider.notifier).set(true);
                backToRegister(context, ref);
              },
              icon: Icons.push_pin_outlined,
              label: 'Keep beside the menu',
            ),
        ],
      ),
      body: queue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => LoadProblem(
          'Could not load the queue.',
          error: e,
          stack: s,
          onRetry: () => ref.invalidate(prepQueueProvider),
        ),
        data: (all) {
          bool atStation(OrderLine l) =>
              station == null || l.item.station == station;
          final orders = [
            for (final o in all)
              if (o.lines.any(atStation)) o,
          ];
          List<Order> at(PrepStage s) => [
            for (final o in orders)
              if (o.prepStage == s) o,
          ];
          final toMake = groupIdentical([
            ...at(PrepStage.queued),
            ...at(PrepStage.making),
          ], where: atStation);

          Widget column(PrepStage s) => _StageColumn(
            stage: s,
            orders: at(s),
            now: now,
            atStation: atStation,
          );

          return LayoutBuilder(
            builder: (context, box) {
              final wide = box.maxWidth >= 900;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _StationChips(station: station),
                  if (toMake.isNotEmpty) _ToMake(groups: toMake),
                  if (wide)
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final s in [
                            PrepStage.queued,
                            PrepStage.making,
                            PrepStage.ready,
                          ])
                            Expanded(child: column(s)),
                        ],
                      ),
                    )
                  else ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: NahumSpace.md,
                      ),
                      child: SegmentedButton<PrepStage>(
                        segments: [
                          for (final s in [
                            PrepStage.queued,
                            PrepStage.making,
                            PrepStage.ready,
                          ])
                            ButtonSegment(
                              value: s,
                              label: Text('${s.label} (${at(s).length})'),
                            ),
                        ],
                        selected: {_tab},
                        showSelectedIcon: false,
                        onSelectionChanged: (v) =>
                            setState(() => _tab = v.first),
                      ),
                    ),
                    Expanded(child: column(_tab)),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _StationChips extends ConsumerWidget {
  const _StationChips({required this.station});

  final Station? station;

  static const _labels = {
    null: 'Everything',
    Station.bar: 'Bar',
    Station.kitchen: 'Kitchen',
    Station.pastry: 'Pastry',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(NahumSpace.sm),
      child: Wrap(
        spacing: NahumSpace.sm,
        children: [
          for (final MapEntry(:key, :value) in _labels.entries)
            ChoiceChip(
              label: Text(value),
              selected: station == key,
              showCheckmark: false,
              onSelected: (_) =>
                  ref.read(queueStationProvider.notifier).set(key),
            ),
        ],
      ),
    );
  }
}

/// "3× Spanish Latte · Iced 16oz" across every order not ready yet.
class _ToMake extends StatelessWidget {
  const _ToMake({required this.groups});

  final List<PrepGroup> groups;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(
        NahumSpace.md,
        0,
        NahumSpace.md,
        NahumSpace.sm,
      ),
      padding: const EdgeInsets.all(NahumSpace.md),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: const BorderRadius.all(NahumRadius.small),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('To make', style: text.titleMedium),
          const SizedBox(height: NahumSpace.xs),
          Wrap(
            spacing: NahumSpace.lg,
            runSpacing: NahumSpace.xs,
            children: [
              for (final g in groups)
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${g.quantity}× ',
                        style: text.titleMedium,
                      ),
                      TextSpan(
                        text:
                            '${g.sample.item.name} · ${g.sample.variant.name}',
                        style: text.bodyLarge,
                      ),
                      if (g.sample.modifiers.isNotEmpty)
                        TextSpan(
                          text:
                              ' · ${g.sample.modifiers.map((m) => m.name).join(', ')}',
                          style: text.bodyLarge!.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StageColumn extends StatelessWidget {
  const _StageColumn({
    required this.stage,
    required this.orders,
    required this.now,
    required this.atStation,
  });

  final PrepStage stage;
  final List<Order> orders;
  final DateTime now;
  final bool Function(OrderLine) atStation;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            NahumSpace.md,
            NahumSpace.sm,
            NahumSpace.md,
            0,
          ),
          child: Text(
            '${stage.label}  ·  ${orders.length}',
            style: text.titleLarge,
          ),
        ),
        if (stage == PrepStage.ready && orders.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NahumSpace.md),
            child: Text(
              'Call out: ${orders.map(callName).join(', ')}',
              style: text.headlineSmall,
            ),
          ),
        Expanded(
          child: orders.isEmpty
              ? Center(
                  child: Text(
                    stage == PrepStage.queued ? 'No new orders' : 'None',
                    style: text.bodyLarge,
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(NahumSpace.sm),
                  children: [
                    for (final o in orders)
                      Padding(
                        padding: const EdgeInsets.all(NahumSpace.sm),
                        child: QueueCard(
                          order: o,
                          now: now,
                          atStation: atStation,
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// One order on the queue with the button that moves it on.
class QueueCard extends ConsumerWidget {
  const QueueCard({
    super.key,
    required this.order,
    required this.now,
    required this.atStation,
    this.compact = false,
  });

  /// Beside the menu, where there is less room.
  final bool compact;
  final Order order;
  final DateTime now;
  final bool Function(OrderLine) atStation;

  static const _actions = {
    PrepStage.queued: 'Start making',
    PrepStage.making: 'Ready',
    PrepStage.ready: 'Picked up',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final waited = now.difference(order.createdAt).inMinutes;
    final late = order.prepStage != PrepStage.ready && waited >= 15;
    final slow = order.prepStage != PrepStage.ready && waited >= 8;
    final actions = ref.read(queueActionsProvider);

    return PaperSlip(
      taped: false,
      child: Padding(
        padding: EdgeInsets.all(compact ? 12 : NahumSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.customerName == null
                        ? '#${order.number}'
                        : '#${order.number}  ·  ${order.customerName}',

                    style: compact ? text.titleMedium : text.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  waited < 1 ? 'just now' : '$waited min',
                  style: text.titleMedium!.copyWith(
                    color: late
                        ? scheme.error
                        : slow
                        ? scheme.tertiary
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            Text(
              [
                order.typeLabel,
                if (order.balance > Money.zero) 'Not paid yet',
              ].join('  ·  '),
              style: text.bodySmall!.copyWith(
                color: order.balance > Money.zero
                    ? scheme.error
                    : scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: NahumSpace.xs),
            for (final l in order.lines.where(atStation))
              Padding(
                padding: const EdgeInsets.only(top: NahumSpace.xs),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${l.quantity}× ${l.item.name}',
                        style: text.titleMedium,
                      ),
                      TextSpan(
                        text: '  ${l.variant.name}',
                        style: text.bodyMedium,
                      ),
                      for (final m in l.modifiers)
                        TextSpan(
                          text: '\n  + ${m.name}',
                          style: text.bodyLarge!.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      if (l.note != null)
                        TextSpan(
                          text: '\n  “${l.note}”',
                          style: text.bodyLarge!.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: NahumSpace.sm),
            Row(
              children: [
                if (order.prepStage != PrepStage.queued)
                  IconButton(
                    tooltip: 'Move back to ${order.prepStage.previous.label}',
                    onPressed: () =>
                        actions.move(order, order.prepStage.previous),
                    icon: const Icon(Icons.undo),
                  ),
                Expanded(
                  child: FilledButton(
                    onPressed: () => actions.move(order, order.prepStage.next),
                    child: Text(_actions[order.prepStage]!),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
