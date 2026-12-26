import 'dart:io';

import 'package:flutter/material.dart';
import 'package:nahum_ui/nahum_ui.dart';

import 'app.dart';
import 'common/problem.dart';
import 'data/device/device.dart';
import 'data/photo_store.dart';
import 'data/problem_log.dart';
import 'data/store/protection.dart';
import 'data/store/store.dart';
import 'features/backup/backup_service.dart';
import 'features/practice/practice_host.dart';
import 'features/recovery/locked_store_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorWidget.builder = (_) => const Material(
    child: Center(
      child: Text(
        'This part could not be shown. Go back and open it again.',
        textAlign: TextAlign.center,
      ),
    ),
  );
  await _open();
}

/// Everything stays in the app's private folder on this device.
Future<void> _open() async {
  final Directory folder;
  try {
    folder = await openDevice(onStopped: _stopped);
  } catch (e, s) {
    return _cannotStart(
      e is AlreadyOpen
          ? 'Café Nahum is already open in another tab or window. Close that '
                'one first.'
          : 'This device would not let the app keep records. Check that it '
                'has free space and that you are not in private browsing.',
      e,
      s,
      _open,
    );
  }
  ProblemLog.start(folder);
  await _start(folder);
}

/// The browser refused to keep a change, so what is on screen may not be
/// saved. Starting again shows what is.
void _stopped() => _cannotStart(
  'The browser stopped saving, so the last thing you did may not be kept. '
  'Check that this device has free space, then start again.',
  StateError('The browser stopped saving'),
  null,
  reloadApp,
);

void _cannotStart(
  String message,
  Object error,
  StackTrace? stack,
  VoidCallback again,
) => runApp(
  _BeforeTheRegister(
    Scaffold(
      body: LoadProblem(
        message,
        key: UniqueKey(),
        error: error,
        stack: stack,
        onRetry: again,
      ),
    ),
  ),
);

/// Opens the café's records and shows the register, or what to do when
/// they cannot be opened.
Future<void> _start(Directory folder, {Protection? protection}) async {
  try {
    final store = await openStore(folder, protection: protection);
    final photos = await PhotoStore.open();
    await finishRestoringPhotos(store.db, photos);
    runApp(
      PracticeHost(
        key: UniqueKey(),
        db: store.db,
        protection: store.protection,
        photos: photos,
        practicePhotos: () async =>
            PhotoStore(await Directory.systemTemp.createTemp('nahum-practice')),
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
    _cannotStart(
      'The café\'s records could not be opened. They are still on this '
      'device. Check that it has free space and that the app is not '
      'already open.',
      e,
      s,
      () => _start(folder),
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
