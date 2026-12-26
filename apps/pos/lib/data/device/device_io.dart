import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

/// Gets the device ready to keep records and returns the app's private
/// folder. [onStopped] is only for browsers.
Future<Directory> openDevice({required void Function() onStopped}) async {
  final folder = await appFolder();
  await folder.create(recursive: true);
  // SQLite's usual place for temporary files is closed to Android apps.
  sqlite3.tempDirectory = (await getTemporaryDirectory()).path;
  return folder;
}

Future<Directory> appFolder() => getApplicationSupportDirectory();

/// Only a browser needs its page loaded again.
void reloadApp() {}

bool get canPickFolder => Platform.isWindows || Platform.isLinux;

bool get hasCamera => Platform.isAndroid || Platform.isIOS;

/// Asks where to save [bytes]. False if cancelled.
Future<bool> saveFile(String name, Uint8List bytes, String mimeType) async =>
    await FilePicker.saveFile(
      fileName: name,
      bytes: bytes,
      mimeType: mimeType,
      dialogTitle: 'Save $name',
    ) !=
    null;
