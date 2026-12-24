import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'data/photo_store.dart';
import 'data/providers.dart';
import 'features/backup/backup_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Everything stays in the app's private folder on this device.
  final db = PosDatabase(
    driftDatabase(
      name: 'cafe_nahum',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    ),
  );
  final photos = await PhotoStore.open();
  await finishRestoringPhotos(db, photos);

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        photoStoreProvider.overrideWithValue(photos),
      ],
      child: const NahumPosApp(),
    ),
  );
}
