import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../data/providers.dart';

/// The business day the Money screen shows. Starts at today.
final moneyDayProvider = NotifierProvider<MoneyDay, DateTime>(MoneyDay.new);

class MoneyDay extends Notifier<DateTime> {
  @override
  DateTime build() => today();

  DateTime today() =>
      ref.read(databaseProvider).businessDay.dateOf(ref.read(clockProvider)());

  bool get isToday => state == today();

  void set(DateTime day) => state = DateTime(day.year, day.month, day.day);

  void previous() => state = DateTime(state.year, state.month, state.day - 1);

  void next() {
    if (!isToday) state = DateTime(state.year, state.month, state.day + 1);
  }
}

final moneySummaryProvider = FutureProvider<MoneySummary>((ref) {
  final day = ref.watch(moneyDayProvider);
  return ref.watch(databaseProvider).moneySummary(day);
});

/// Above this, the Money screen suggests moving cash to the safe.
const drawerLimit = Money.pesos(5000);
