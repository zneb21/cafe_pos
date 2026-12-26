import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:sqlite3/wasm.dart';

import 'browser_store.dart';

/// Holds the café's database in memory for SQLite and saves it in the
/// browser's storage.
///
/// SQLite removes its journal at the moment a change is complete. Only
/// then are the changed blocks taken, and they are saved in one step, so
/// what is kept is always a whole number of finished changes.
final class BrowserRecords extends BaseVirtualFileSystem {
  BrowserRecords._(this._store, this._onStopped) : super(name: 'cafe-nahum');

  static const path = '/cafe_nahum.sqlite';
  static const _journal = '$path-journal';
  static const _block = 4096;

  final BrowserStore _store;
  final void Function() _onStopped;
  final _memory = InMemoryFileSystem();

  /// Blocks SQLite wrote since the last finished change.
  final _touched = <int>{};
  bool _resized = false;

  /// Finished changes that are not saved yet.
  var _waiting = <int, Uint8List>{};
  int? _waitingLength;
  Future<void>? _saving;
  Object? _failure;

  static Future<BrowserRecords> load(
    BrowserStore store, {
    required void Function() onStopped,
  }) async {
    final records = BrowserRecords._(store, onStopped);
    final saved = await store.readRecords();
    if (saved.length > 0) {
      final file = records._memory
          .xOpen(Sqlite3Filename(path), SqlFlag.SQLITE_OPEN_CREATE)
          .file;
      for (final (number, bytes) in saved.blocks) {
        file.xWrite(bytes, number * _block);
      }
      file.xTruncate(saved.length);
    }
    return records;
  }

  /// The database as it is now, or null if there is none yet. Only while
  /// nothing has it open.
  Uint8List? get bytes {
    final data = _memory.fileData[path];
    return data == null || data.isEmpty ? null : Uint8List.fromList(data);
  }

  /// Takes what SQLite has finished writing, to be saved.
  void finished() {
    if (_touched.isEmpty && !_resized) return;
    final data = _memory.fileData[path];
    final length = data?.length ?? 0;
    if (data != null) {
      final all = data.buffer.asUint8List(data.offsetInBytes, length);
      for (final number in _touched) {
        final from = number * _block;
        if (from >= length) continue;
        _waiting[number] = Uint8List.fromList(
          Uint8List.sublistView(all, from, min(from + _block, length)),
        );
      }
    }
    _touched.clear();
    _resized = false;
    _waitingLength = length;
    _saving ??= _save();
  }

  Future<void> _save() async {
    try {
      while (_waitingLength != null) {
        final length = _waitingLength!;
        final end = (length + _block - 1) ~/ _block;
        final blocks = _waiting..removeWhere((number, _) => number >= end);
        _waiting = {};
        _waitingLength = null;
        await _store.writeRecords(blocks, length: length, end: end);
      }
    } catch (e) {
      // What is on screen is now ahead of what is kept, so nothing more is
      // accepted until the app starts again from what is kept.
      _failure = e;
      _onStopped();
    } finally {
      _saving = null;
    }
  }

  /// Completes when every finished change is kept.
  Future<void> saved() async {
    await _saving;
    check();
  }

  void check() {
    if (_failure case final e?) throw e;
  }

  @override
  XOpenResult xOpen(Sqlite3Filename name, int flags) {
    final opened = _memory.xOpen(name, flags);
    if (name.path != path) return opened;
    return (outFlags: opened.outFlags, file: _RecordsFile(this, opened.file));
  }

  @override
  void xDelete(String path, int syncDir) {
    _memory.xDelete(path, syncDir);
    if (path == _journal) finished();
  }

  @override
  int xAccess(String path, int flags) => _memory.xAccess(path, flags);

  @override
  String xFullPathName(String path) => _memory.xFullPathName(path);

  @override
  void xSleep(Duration duration) {}
}

class _RecordsFile extends BaseVfsFile {
  _RecordsFile(this._records, this._file);

  final BrowserRecords _records;
  final VirtualFileSystemFile _file;

  @override
  void xWrite(Uint8List buffer, int fileOffset) {
    _file.xWrite(buffer, fileOffset);
    const size = BrowserRecords._block;
    final last = (fileOffset + buffer.length - 1) ~/ size;
    for (var number = fileOffset ~/ size; number <= last; number++) {
      _records._touched.add(number);
    }
  }

  @override
  void xTruncate(int size) {
    _file.xTruncate(size);
    _records._resized = true;
  }

  @override
  int readInto(Uint8List buffer, int offset) =>
      throw UnsupportedError('xRead is used instead');

  @override
  void xRead(Uint8List target, int fileOffset) =>
      _file.xRead(target, fileOffset);

  @override
  void xClose() => _file.xClose();
  @override
  void xSync(int flags) {}
  @override
  int xFileSize() => _file.xFileSize();
  @override
  void xLock(int mode) => _file.xLock(mode);
  @override
  void xUnlock(int mode) => _file.xUnlock(mode);
  @override
  int xCheckReservedLock() => _file.xCheckReservedLock();
}

/// Answers a change only once it is kept, as a database on a disk would.
class WaitUntilSaved extends QueryInterceptor {
  WaitUntilSaved(this._records, this._db);

  final BrowserRecords _records;
  final CommonDatabase _db;

  Future<T> _kept<T>(Future<T> Function() work) async {
    _records.check();
    final result = await work();
    if (_db.autocommit) _records.finished();
    await _records.saved();
    return result;
  }

  @override
  Future<bool> ensureOpen(QueryExecutor executor, QueryExecutorUser user) =>
      _kept(() => executor.ensureOpen(user));

  @override
  Future<void> commitTransaction(TransactionExecutor inner) =>
      _kept(inner.send);

  @override
  Future<void> rollbackTransaction(TransactionExecutor inner) =>
      _kept(inner.rollback);

  @override
  Future<void> runBatched(
    QueryExecutor executor,
    BatchedStatements statements,
  ) => _kept(() => executor.runBatched(statements));

  @override
  Future<void> runCustom(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _kept(() => executor.runCustom(statement, args));

  @override
  Future<int> runInsert(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _kept(() => executor.runInsert(statement, args));

  @override
  Future<int> runUpdate(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _kept(() => executor.runUpdate(statement, args));

  @override
  Future<int> runDelete(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _kept(() => executor.runDelete(statement, args));

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _kept(() => executor.runSelect(statement, args));
}
