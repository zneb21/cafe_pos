import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/device_prefs.dart';
import '../../data/providers.dart';
import 'queue_providers.dart';
import 'queue_screen.dart';

/// The making queue as a column beside the menu, for one person who both
/// sells and makes. What is ready to hand over comes first.
class QueueDock extends ConsumerStatefulWidget {
  const QueueDock({super.key});

  @override
  ConsumerState<QueueDock> createState() => _QueueDockState();
}

class _QueueDockState extends ConsumerState<QueueDock> {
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
    final orders = ref.watch(prepQueueProvider).value ?? const <Order>[];
    final now = ref.watch(clockProvider)();
    final text = Theme.of(context).textTheme;
    return ColoredBox(
      color: NahumLook.of(context).counter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: NahumSpace.md,
              top: NahumSpace.sm,
            ),
            child: Row(
              children: [
                Expanded(child: Text('To make', style: text.headlineSmall)),
                IconButton(
                  tooltip: 'Hide the queue',
                  onPressed: () =>
                      ref.read(queueDockedProvider.notifier).set(false),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Expanded(
            child: orders.isEmpty
                ? const EmptyNote(
                    title: 'All caught up',
                    body: 'New orders show up here.',
                  )
                : ListView(
                    padding: const EdgeInsets.all(NahumSpace.sm),
                    children: [
                      for (final stage in const [
                        PrepStage.ready,
                        PrepStage.making,
                        PrepStage.queued,
                      ])
                        if (orders.where((o) => o.prepStage == stage).toList()
                            case final here when here.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              NahumSpace.sm,
                              NahumSpace.sm,
                              0,
                              NahumSpace.xs,
                            ),
                            child: Text(stage.label, style: text.titleMedium),
                          ),
                          for (final o in here)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: NahumSpace.sm,
                              ),
                              child: QueueCard(
                                order: o,
                                now: now,
                                atStation: (_) => true,
                                compact: true,
                              ),
                            ),
                        ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
