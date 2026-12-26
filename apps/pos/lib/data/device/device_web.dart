import 'dart:async';
import 'dart:io' show Directory, IOOverrides;
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart';

import 'already_open.dart';
import 'browser_files.dart';
import 'browser_records.dart';
import 'browser_store.dart';

/// The café's database in this browser, for the store.
late BrowserRecords browserRecords;

/// Gets the browser ready to keep records. [onStopped] is called if it
/// later refuses to keep any more.
Future<Directory> openDevice({required void Function() onStopped}) async {
  await _onlyOneTab();
  final store = await BrowserStore.open();
  IOOverrides.global = await BrowserFiles.open(store);
  browserRecords = await BrowserRecords.load(store, onStopped: onStopped);
  // Asks the browser not to clear the records when space runs low.
  unawaited(
    window.navigator.storage
        .persist()
        .toDart
        .then((_) {})
        .catchError((Object _) {}),
  );
  final folder = await appFolder();
  return folder.create(recursive: true);
}

Future<Directory> appFolder() async => Directory(BrowserFiles.appFolder);

/// Whether a newer version has been fetched and is waiting. The page finds
/// out; see web/index.html.
final ValueListenable<bool> newVersionReady = () {
  final ready = ValueNotifier(window.has('useNewVersion'));
  window.addEventListener(
    'new-version',
    ((Event _) => ready.value = true).toJS,
  );
  return ready;
}();

/// Starts the app again as the new version, once everything is kept.
Future<void> useNewVersion() async {
  await browserRecords.saved();
  window.callMethod<JSAny?>('useNewVersion'.toJS);
}

void reloadApp() => window.location.reload();

bool get canPickFolder => false;

bool get hasCamera => switch (defaultTargetPlatform) {
  TargetPlatform.android || TargetPlatform.iOS => true,
  _ => false,
};

bool _mine = false;

/// Holds a lock for as long as this page is open.
Future<void> _onlyOneTab() async {
  if (_mine || !window.navigator.has('locks')) return;
  // A page being reloaded may take a moment to let go.
  for (var attempt = 0; attempt < 10; attempt++) {
    final answer = Completer<bool>();
    unawaited(
      window.navigator.locks
          .request(
            'cafe-nahum',
            LockOptions(ifAvailable: true),
            (Lock? lock) {
              answer.complete(lock != null);
              return lock == null
                  ? Future<JSAny?>.value().toJS
                  : Completer<JSAny?>().future.toJS;
            }.toJS,
          )
          .toDart
          .then((_) {}),
    );
    if (await answer.future) {
      _mine = true;
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
  throw const AlreadyOpen();
}

/// Phones and tablets open the share sheet, where "Save to Files" is.
/// Computers put the file in Downloads. False if cancelled.
Future<bool> saveFile(String name, Uint8List bytes, String mimeType) async {
  final file = File([bytes.toJS].toJS, name, FilePropertyBag(type: mimeType));
  final data = ShareData(files: [file].toJS);
  if (hasCamera &&
      window.navigator.has('canShare') &&
      window.navigator.canShare(data)) {
    var shared = await _share(data);
    // Safari only shares right after a tap, and making a large backup can
    // take longer than it allows.
    shared ??= await _askForTap(name) ? await _share(data) : false;
    if (shared != null) return shared;
  }
  final url = URL.createObjectURL(file);
  final link = HTMLAnchorElement()
    ..href = url
    ..download = name;
  document.body!.append(link);
  link
    ..click()
    ..remove();
  Timer(const Duration(minutes: 1), () => URL.revokeObjectURL(url));
  return true;
}

/// Whether it was shared; null if the browser wants a fresh tap.
Future<bool?> _share(ShareData data) async {
  try {
    await window.navigator.share(data).toDart;
    return true;
  } catch (e) {
    final name = (e as JSObject).getProperty<JSString?>('name'.toJS)?.toDart;
    return name == 'AbortError' ? false : null;
  }
}

/// A button of the browser's own, because its tap has to be fresh.
Future<bool> _askForTap(String name) {
  final answer = Completer<bool>();
  final dialog = document.createElement('dialog') as HTMLDialogElement;
  final text = HTMLParagraphElement()..textContent = '$name is ready.';
  HTMLButtonElement button(String label, bool value) => HTMLButtonElement()
    ..textContent = label
    ..onclick = (Event _) {
      dialog
        ..close()
        ..remove();
      answer.complete(value);
    }.toJS;
  dialog
    ..className = 'save-file'
    ..append(text)
    ..append(button('Cancel', false))
    ..append(button('Save', true));
  document.body!.append(dialog);
  dialog.showModal();
  return answer.future;
}
