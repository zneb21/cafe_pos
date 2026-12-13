import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';

import '../../data/providers.dart';

/// Which photos the gallery shows.
final class PhotoFilter {
  const PhotoFilter({this.day, this.methodId});

  /// A business day, or null for every day.
  final DateTime? day;

  /// A payment method id, or null for every method.
  final String? methodId;
}

final photoFilterProvider = NotifierProvider<PhotoFilterNotifier, PhotoFilter>(
  PhotoFilterNotifier.new,
);

class PhotoFilterNotifier extends Notifier<PhotoFilter> {
  @override
  PhotoFilter build() {
    final db = ref.watch(databaseProvider);
    return PhotoFilter(day: db.businessDay.dateOf(ref.watch(clockProvider)()));
  }

  void setDay(DateTime? day) =>
      state = PhotoFilter(day: day, methodId: state.methodId);

  void setMethod(String? methodId) =>
      state = PhotoFilter(day: state.day, methodId: methodId);
}

final paymentPhotosProvider = FutureProvider<List<PaymentPhotoEntry>>((ref) {
  final filter = ref.watch(photoFilterProvider);
  return ref
      .watch(databaseProvider)
      .paymentPhotoEntries(day: filter.day, methodId: filter.methodId);
});
