import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/common.dart' show SqliteException;

/// What went wrong, kept in a small file on this device so the owner can
/// hand it to whoever looks after the app. Nothing is sent anywhere, and
/// no order, customer or payment details are written.
abstract final class ProblemLog {
  static File? _file;
  static const _maxBytes = 200 * 1024;

  /// Starts keeping problems in [folder], including ones no screen caught.
  static void start(Directory folder) {
    _file = File(p.join(folder.path, 'problems.log'));
    final before = FlutterError.onError;
    FlutterError.onError = (details) {
      add(details.exception, details.stack);
      before?.call(details);
    };
    PlatformDispatcher.instance.onError = (e, s) {
      add(e, s);
      return true;
    };
  }

  static void add(Object error, [StackTrace? stack]) {
    debugPrint('$error\n${stack ?? ''}');
    final file = _file;
    if (file == null) return;
    try {
      if (file.existsSync() && file.lengthSync() > _maxBytes) {
        // Keep the newer half.
        final text = file.readAsStringSync();
        file.writeAsStringSync(text.substring(text.length ~/ 2));
      }
      file.writeAsStringSync(
        '${DateTime.now().toIso8601String()}  ${describe(error)}\n'
        '${_top(stack)}\n',
        mode: FileMode.append,
        flush: true,
      );
    } catch (_) {
      // A full disk must not turn one problem into two.
    }
  }

  /// The kind of error without any values from the café's records:
  /// database errors would otherwise repeat the row being saved.
  static String describe(Object error) {
    if (error is SqliteException) {
      return 'SqliteException ${error.extendedResultCode}: ${error.message}';
    }
    if (error is FileSystemException) {
      return '${error.runtimeType}: ${error.message} (${error.osError})';
    }
    if (error is FlutterError || error is TypeError) {
      return '${error.runtimeType}: ${error.toString().split('\n').first}';
    }
    return '${error.runtimeType}';
  }

  static String _top(StackTrace? stack) => stack == null
      ? ''
      : stack.toString().split('\n').take(12).map((l) => '    $l').join('\n');

  static Future<String> read() async {
    final file = _file;
    if (file == null || !await file.exists()) return '';
    return file.readAsString();
  }
}
