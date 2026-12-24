import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_ui/nahum_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'app.dart';
import 'common/problem.dart';
import 'data/photo_store.dart';
import 'data/problem_log.dart';
import 'data/providers.dart';
import 'data/store/open_store.dart';
import 'data/store/protection.dart';
import 'features/backup/backup_service.dart';
import 'features/recovery/locked_store_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Everything stays in the app's private folder on this device.
  final folder = await getApplicationSupportDirectory();
  await folder.create(recursive: true);
  ProblemLog.start(folder);
  ErrorWidget.builder = (_) => const Material(
    child: Center(
      child: Text(
        'This part could not be shown. Go back and open it again.',
        textAlign: TextAlign.center,
      ),
    ),
  );
  // SQLite's usual place for temporary files is closed to Android apps.
  sqlite3.tempDirectory = (await getTemporaryDirectory()).path;
  await _start(folder);
}

/// Opens the café's records and shows the register, or what to do when
/// they cannot be opened.
Future<void> _start(Directory folder, {Protection? protection}) async {
  try {
    final store = await openStore(folder, protection: protection);
    final photos = await PhotoStore.open();
    await finishRestoringPhotos(store.db, photos);
    runApp(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(store.db),
          protectionProvider.overrideWithValue(store.protection),
          photoStoreProvider.overrideWithValue(photos),
        ],
        child: const NahumPosApp(),
      ),
    );
  } on StoreLocked catch (e) {
    runApp(
      _BeforeTheRegister(
        LockedStoreScreen(
          onCode: (code) async {
            await e.protection.recoverKey(code);
            await _start(folder, protection: e.protection);
          },
          onStartEmpty: () async {
            await setLockedStoreAside(folder);
            await _start(folder);
          },
        ),
      ),
    );
  } catch (e, s) {
    runApp(
      _BeforeTheRegister(
        Scaffold(
          body: LoadProblem(
            'The café\'s records could not be opened. They are still on this '
            'device. Check that it has free space and that the app is not '
            'already open.',
            key: UniqueKey(),
            error: e,
            stack: s,
            onRetry: () => _start(folder),
          ),
        ),
      ),
    );
  }
}

class _BeforeTheRegister extends StatelessWidget {
  const _BeforeTheRegister(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Café Nahum',
    debugShowCheckedModeBanner: false,
    theme: NahumTheme.paper(),
    darkTheme: NahumTheme.nightShift(),
    home: child,
  );
}
