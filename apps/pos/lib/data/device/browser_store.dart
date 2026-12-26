import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:web/web.dart';

/// The browser's own database (IndexedDB), where the web app keeps its
/// records and files. Each method is one transaction: all of it is kept,
/// or none of it.
class BrowserStore {
  BrowserStore._(this._db);

  static const _name = 'cafe_nahum';
  static const _records = 'records';
  static const _files = 'files';
  static const _sizes = 'sizes';
  static const _length = 'length';

  IDBDatabase _db;

  /// Acts as a browser that is full.
  @visibleForTesting
  bool refuse = false;

  static Future<BrowserStore> open() async => BrowserStore._(await _connect());

  /// Lets go of the connection, as Safari does by itself.
  @visibleForTesting
  void drop() => _db.close();

  static Future<IDBDatabase> _connect() async {
    final request = window.indexedDB.open(_name, 1);
    request.onupgradeneeded = (Event _) {
      final db = request.result as IDBDatabase;
      for (final store in const [_records, _files, _sizes]) {
        db.createObjectStore(store);
      }
    }.toJS;
    return await _result(request) as IDBDatabase;
  }

  // ------------------------------------------------------------- records

  /// The saved records as (block number, bytes), and their total length.
  Future<({int length, List<(int, Uint8List)> blocks})> readRecords() async {
    late IDBRequest length;
    late IDBRequest keys;
    late IDBRequest blocks;
    await _run(const [_records], 'readonly', (tx) {
      final store = tx.objectStore(_records);
      // Text keys sort after every number.
      final all = IDBKeyRange.bound(0.toJS, double.maxFinite.toJS);
      length = store.get(_length.toJS);
      keys = store.getAllKeys(all);
      blocks = store.getAll(all);
    });
    final numbers = (keys.result! as JSArray<JSNumber>).toDart;
    final bytes = (blocks.result! as JSArray<JSUint8Array>).toDart;
    return (
      length: (length.result as JSNumber?)?.toDartInt ?? 0,
      blocks: [
        for (var i = 0; i < numbers.length; i++)
          (numbers[i].toDartInt, bytes[i].toDart),
      ],
    );
  }

  /// Saves the [blocks] that changed. The records are [length] bytes long
  /// now, so blocks from [end] on are gone.
  Future<void> writeRecords(
    Map<int, Uint8List> blocks, {
    required int length,
    required int end,
  }) => _run(const [_records], 'readwrite', (tx) {
    final store = tx.objectStore(_records);
    for (final MapEntry(:key, :value) in blocks.entries) {
      store.put(value.toJS, key.toJS);
    }
    store
      ..delete(IDBKeyRange.bound(end.toJS, double.maxFinite.toJS))
      ..put(length.toJS, _length.toJS);
  });

  // --------------------------------------------------------------- files

  /// Every file's path and size.
  Future<Map<String, int>> fileSizes() async {
    late IDBRequest keys;
    late IDBRequest sizes;
    await _run(const [_sizes], 'readonly', (tx) {
      final store = tx.objectStore(_sizes);
      keys = store.getAllKeys();
      sizes = store.getAll();
    });
    final paths = (keys.result! as JSArray<JSString>).toDart;
    final values = (sizes.result! as JSArray<JSNumber>).toDart;
    return {
      for (var i = 0; i < paths.length; i++)
        paths[i].toDart: values[i].toDartInt,
    };
  }

  Future<Uint8List?> readFile(String path) async {
    late IDBRequest request;
    await _run(const [_files], 'readonly', (tx) {
      request = tx.objectStore(_files).get(path.toJS);
    });
    return (request.result as JSUint8Array?)?.toDart;
  }

  Future<void> writeFile(String path, Uint8List bytes) =>
      _run(const [_files, _sizes], 'readwrite', (tx) {
        // A copy: a view could drag a much larger buffer along with it.
        tx.objectStore(_files).put(Uint8List.fromList(bytes).toJS, path.toJS);
        tx.objectStore(_sizes).put(bytes.length.toJS, path.toJS);
      });

  Future<void> deleteFiles(Iterable<String> paths) =>
      _run(const [_files, _sizes], 'readwrite', (tx) {
        for (final path in paths) {
          tx.objectStore(_files).delete(path.toJS);
          tx.objectStore(_sizes).delete(path.toJS);
        }
      });

  /// Moves files, replacing any that are already at the new paths.
  Future<void> moveFiles(Map<String, String> paths) =>
      _run(const [_files, _sizes], 'readwrite', (tx) {
        for (final name in const [_files, _sizes]) {
          final store = tx.objectStore(name);
          for (final MapEntry(key: from, value: to) in paths.entries) {
            final read = store.get(from.toJS);
            read.onsuccess = (Event _) {
              store
                ..put(read.result, to.toJS)
                ..delete(from.toJS);
            }.toJS;
          }
        }
      });

  // ------------------------------------------------------------- helpers

  /// Safari drops the connection when the app has been in the background
  /// for a while, so a transaction that fails is tried again on a new one.
  Future<void> _run(
    List<String> stores,
    String mode,
    void Function(IDBTransaction tx) work,
  ) async {
    for (var attempt = 0; ; attempt++) {
      try {
        if (refuse) throw const StorageFailure('refused');
        final tx = _db.transaction(
          stores.map((s) => s.toJS).toList().toJS,
          mode,
        );
        final done = Completer<void>();
        void failed(Event _) {
          if (!done.isCompleted) {
            done.completeError(
              StorageFailure(tx.error?.name ?? 'the change was dropped'),
            );
          }
        }

        tx
          ..oncomplete = ((Event _) => done.complete()).toJS
          ..onerror = failed.toJS
          ..onabort = failed.toJS;
        work(tx);
        return await done.future.timeout(const Duration(seconds: 20));
      } catch (e) {
        if (attempt == 3) throw StorageFailure('$e');
        await Future<void>.delayed(Duration(milliseconds: 200 << attempt));
        try {
          _db.close();
          _db = await _connect().timeout(const Duration(seconds: 5));
        } catch (_) {
          // The next attempt fails too, and is counted.
        }
      }
    }
  }

  static Future<JSAny?> _result(IDBRequest request) {
    final done = Completer<JSAny?>();
    request
      ..onsuccess = ((Event _) => done.complete(request.result)).toJS
      ..onerror = ((Event _) => done.completeError(
        StorageFailure(request.error?.name ?? 'unknown'),
      )).toJS;
    return done.future;
  }
}

/// The browser would not keep something, for example because it is full.
class StorageFailure implements Exception {
  const StorageFailure(this.reason);
  final String reason;

  @override
  String toString() => 'StorageFailure: $reason';
}
