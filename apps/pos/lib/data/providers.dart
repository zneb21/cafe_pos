import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';

import 'photo_store.dart';
import 'receipt_camera.dart';

/// The on-device database, opened in main() and overridden in tests.
final databaseProvider = Provider<PosDatabase>(
  (ref) => throw UnimplementedError('Open the database in main()'),
);

/// Where receipt photos are kept, opened in main() and overridden in tests.
final photoStoreProvider = Provider<PhotoStore>(
  (ref) => throw UnimplementedError('Open the photo store in main()'),
);

final receiptCameraProvider = Provider<ReceiptCamera>(
  (ref) => const DeviceReceiptCamera(),
);

/// The current time. Tests fix it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
