import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../common/day_choice.dart';
import '../../data/providers.dart';

/// The business day the Money screen shows. Starts at today.
final moneyDayProvider = NotifierProvider<DayChoice, DateTime>(DayChoice.new);

final moneySummaryProvider = FutureProvider<MoneySummary>((ref) {
  final day = ref.watch(moneyDayProvider);
  return ref.watch(databaseProvider).moneySummary(day);
});

/// Above this, the Money screen suggests moving cash to the safe.
const drawerLimit = Money.pesos(5000);
