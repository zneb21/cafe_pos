import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../common/range_bar.dart';
import '../../data/providers.dart';

/// The business days the Reports screen covers, first to last.
final reportRangeProvider = NotifierProvider<ReportRangeChoice, ReportRange>(
  ReportRangeChoice.new,
);

final reportProvider = FutureProvider<SalesReport>((ref) {
  final r = ref.watch(reportRangeProvider);
  return ref.watch(databaseProvider).report(r.from, r.to);
});
