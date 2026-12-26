import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/wasm.dart';

import '../device/browser_records.dart';
import '../device/device_web.dart';
import 'protection.dart';

/// Where copies are made and read, in memory only.
final _copies = InMemoryFileSystem(name: 'copies');

final Future<WasmSqlite3> _sqlite = _load();

Future<WasmSqlite3> _load() async {
  final sqlite = await WasmSqlite3.loadFromUrlString('sqlite3.wasm');
  return sqlite
    ..registerVirtualFileSystem(_copies)
    ..registerVirtualFileSystem(browserRecords, makeDefault: true);
}

/// Opens the café's records in this browser. They are not encrypted: a
/// key kept beside them in the same browser would protect nothing.
Future<({PosDatabase db, Protection protection})> openStore(
  Directory folder, {
  Protection? protection,
}) async {
  final guard = protection ?? await Protection.load(folder);
  if (!guard.hasKey) await guard.createKey();

  final before = browserRecords.bytes;
  // Addresses let a copy be written to the other file system.
  final db = (await _sqlite).open(BrowserRecords.path, uri: true);
  final version = db.userVersion;
  if (before != null && version > 0 && version < PosDatabase.currentSchema) {
    final copies = Directory(p.join(folder.path, 'before_upgrades'));
    if (await copies.exists()) await copies.delete(recursive: true);
    await copies.create();
    await File(
      p.join(copies.path, 'schema-$version.sqlite'),
    ).writeAsBytes(before);
  }
  final executor = WasmDatabase.opened(
    db,
  ).interceptWith(WaitUntilSaved(browserRecords, db));
  return (db: PosDatabase(executor), protection: guard);
}

/// A complete copy of [db] as an ordinary SQLite file.
Future<Uint8List> plainCopy(PosDatabase db, Protection protection) async {
  const path = '/backup';
  _copies.fileData.remove(path);
  try {
    await db.copyTo('file:$path?vfs=${_copies.name}');
    return Uint8List.fromList(_copies.fileData[path]!);
  } finally {
    _copies.fileData.remove(path);
  }
}

/// Opens a copy made by [plainCopy] for as long as [use] runs.
Future<T> withCopy<T>(
  Uint8List bytes,
  Future<T> Function(QueryExecutor copy) use,
) async {
  const path = '/restore';
  _copies.fileData.remove(path);
  _copies
      .xOpen(Sqlite3Filename(path), SqlFlag.SQLITE_OPEN_CREATE)
      .file
      .xWrite(bytes, 0);
  try {
    return await use(
      WasmDatabase.opened((await _sqlite).open(path, vfs: _copies.name)),
    );
  } finally {
    _copies.fileData.remove(path);
  }
}

/// An empty database that is never saved, for practising.
Future<QueryExecutor> memoryStore() async =>
    WasmDatabase.inMemory(await _sqlite);

/// Records in a browser are never encrypted, so they are never locked.
Future<void> setLockedStoreAside(Directory folder) =>
    throw UnsupportedError('Nothing is locked in a browser');
