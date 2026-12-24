import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../data/providers.dart';
import '../day/day_providers.dart';

/// Today's orders still on the making queue, oldest first.
final prepQueueProvider = FutureProvider<List<Order>>(
  (ref) =>
      ref.watch(databaseProvider).prepQueue(ref.watch(businessTodayProvider)),
);

/// Which station's items the queue shows. Null: everything.
final queueStationProvider = NotifierProvider<QueueStation, Station?>(
  QueueStation.new,
);

class QueueStation extends Notifier<Station?> {
  @override
  Station? build() => null;

  void set(Station? station) => state = station;
}

final queueActionsProvider = Provider<QueueActions>(QueueActions.new);

class QueueActions {
  QueueActions(this._ref);

  final Ref _ref;

  Future<void> move(Order order, PrepStage stage) async {
    await _ref
        .read(databaseProvider)
        .setPrepStage(order.id, stage, _ref.read(clockProvider)());
    _ref.invalidate(prepQueueProvider);
  }
}

/// What to call the order by: the customer's name, else its number.
String callName(Order order) => order.customerName ?? '#${order.number}';
