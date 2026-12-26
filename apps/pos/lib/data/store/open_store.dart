import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/native.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sql;

import '../problem_log.dart';
import 'protection.dart';

const _dbName = 'cafe_nahum.sqlite';

/// How many copies made before a database upgrade are kept.
const _keepUpgradeCopies = 2;

/// Opens the café's records in [folder], encrypting them first when the
/// owner has a recovery code and this kind of device supports it.
Future<({PosDatabase db, Protection protection})> openStore(
  Directory folder, {
  Protection? protection,
}) async {
  final guard = protection ?? await Protection.load(folder);
  final file = File(p.join(folder.path, _dbName));
  await _finishInterruptedSwap(file);

  final exists = await file.exists() && await file.length() > 0;
  var encrypted = exists && !await isPlainDatabase(file);
  if (!guard.hasKey) {
    if (encrypted) throw StoreLocked(guard);
    await guard.createKey();
  }

  final key = await guard.databaseKey();
  if (encrypted && !_opens(file, key)) throw StoreLocked(guard);
  if (exists && !encrypted && guard.hasCode && guard.encryptsDatabase) {
    try {
      await encryptDatabase(file, key);
      encrypted = true;
      await _encryptUpgradeCopies(folder, key);
    } catch (e, s) {
      // The records matter more than the encryption: carry on as before.
      ProblemLog.add(e, s);
      encrypted = !await isPlainDatabase(file);
    }
  }
  if (exists) await _copyBeforeUpgrade(folder, file, encrypted ? key : null);

  final executor = NativeDatabase.createInBackground(
    file,
    setup: _setup(encrypted ? key : null),
  );
  return (db: PosDatabase(executor), protection: guard);
}

/// Built apart from [openStore] so the background isolate receives only
/// the key.
DatabaseSetup _setup(String? key) => (db) {
  if (key != null) _unlock(db, key);
};

void _unlock(sql.Database db, String key) =>
    db.execute("PRAGMA key = \"x'$key'\"");

Future<bool> isPlainDatabase(File file) async {
  final raf = await file.open();
  try {
    final head = await raf.read(15);
    return String.fromCharCodes(head) == 'SQLite format 3';
  } finally {
    await raf.close();
  }
}

bool _opens(File file, String key) {
  final db = sql.sqlite3.open(file.path);
  try {
    _unlock(db, key);
    db.select('SELECT count(*) FROM sqlite_master');
    return true;
  } on sql.SqliteException catch (e) {
    if (e.resultCode == 26) return false;
    rethrow;
  } finally {
    db.close();
  }
}

/// Replaces a plain database with an encrypted copy. The original is only
/// removed after the copy has been opened, checked and compared.
Future<void> encryptDatabase(File file, String key) async {
  final copy = File('${file.path}.encrypting');
  final original = File('${file.path}.plain');
  if (await copy.exists()) await copy.delete();

  final Map<String, int> before;
  final plain = sql.sqlite3.open(file.path);
  try {
    before = _counts(plain);
    plain.execute('VACUUM INTO ?', [copy.path]);
  } finally {
    plain.close();
  }
  final fresh = sql.sqlite3.open(copy.path);
  try {
    fresh.execute("PRAGMA rekey = \"x'$key'\"");
  } finally {
    fresh.close();
  }
  if (await isPlainDatabase(copy)) {
    throw StateError('The copy was not encrypted');
  }
  final check = sql.sqlite3.open(copy.path);
  try {
    _unlock(check, key);
    final sound = check.select('PRAGMA integrity_check').single.values.first;
    final after = _counts(check);
    if (sound != 'ok' ||
        after.length != before.length ||
        before.entries.any((e) => after[e.key] != e.value)) {
      throw StateError('The encrypted copy does not match');
    }
  } finally {
    check.close();
  }

  await file.rename(original.path);
  await copy.rename(file.path);
  await original.delete();
}

/// If the app stopped between the two renames above, goes back to the
/// original.
Future<void> _finishInterruptedSwap(File file) async {
  final original = File('${file.path}.plain');
  if (!await original.exists()) return;
  if (await file.exists()) {
    // The checked copy is in place; only the clean-up was missed.
    await original.delete();
  } else {
    await original.rename(file.path);
  }
}

Map<String, int> _counts(sql.Database db) => {
  'user_version': db.userVersion,
  for (final row in db.select(
    "SELECT name FROM sqlite_master WHERE type = 'table'",
  ))
    row['name'] as String:
        db.select('SELECT count(*) FROM "${row['name']}"').single.values.first!
            as int,
};

/// A complete copy of [db] as an ordinary SQLite file.
Future<Uint8List> plainCopy(PosDatabase db, Protection protection) async {
  final temp = await Directory.systemTemp.createTemp('nahum-backup');
  try {
    final copy = File(p.join(temp.path, _dbName));
    await db.copyTo(copy.path);
    if (!await isPlainDatabase(copy)) {
      // The backup is locked as a whole instead, so that it can be opened
      // on another device.
      decryptCopy(copy.path, await protection.databaseKey());
    }
    return await copy.readAsBytes();
  } finally {
    await temp.delete(recursive: true);
  }
}

/// Opens a copy made by [plainCopy] for as long as [use] runs.
Future<T> withCopy<T>(
  Uint8List bytes,
  Future<T> Function(QueryExecutor copy) use,
) async {
  final temp = await Directory.systemTemp.createTemp('nahum-restore');
  try {
    final file = File(p.join(temp.path, _dbName));
    await file.writeAsBytes(bytes, flush: true);
    return await use(NativeDatabase(file));
  } finally {
    await temp.delete(recursive: true);
  }
}

/// An empty database that is never saved, for practising.
Future<QueryExecutor> memoryStore() async => NativeDatabase.memory();

/// Turns an encrypted copy into a plain database, to go inside a backup
/// that is locked as a whole.
void decryptCopy(String path, String key) {
  final db = sql.sqlite3.open(path);
  try {
    _unlock(db, key);
    db.execute("PRAGMA rekey = ''");
  } finally {
    db.close();
  }
}

/// An app update may change how records are stored. The file is kept as it
/// was first, so an update that goes wrong loses nothing.
Future<void> _copyBeforeUpgrade(
  Directory folder,
  File file,
  String? key,
) async {
  final int version;
  final db = sql.sqlite3.open(file.path);
  try {
    if (key != null) _unlock(db, key);
    version = db.userVersion;
  } finally {
    db.close();
  }
  if (version == 0 || version >= PosDatabase.currentSchema) return;
  final copies = Directory(p.join(folder.path, 'before_upgrades'));
  await copies.create(recursive: true);
  await file.copy(
    p.join(copies.path, 'schema-${version.toString().padLeft(4, '0')}.sqlite'),
  );
  final all = [
    await for (final f in copies.list())
      if (f is File) f,
  ]..sort((a, b) => b.path.compareTo(a.path));
  for (final old in all.skip(_keepUpgradeCopies)) {
    await old.delete();
  }
}

Future<void> _encryptUpgradeCopies(Directory folder, String key) async {
  final copies = Directory(p.join(folder.path, 'before_upgrades'));
  if (!await copies.exists()) return;
  for (final f in await copies.list().toList()) {
    if (f is File && await isPlainDatabase(f)) await encryptDatabase(f, key);
  }
}

/// Puts records nobody can open aside, to start again with an empty app
/// (and usually restore a backup). They are kept, not deleted.
Future<void> setLockedStoreAside(Directory folder) async {
  final n = DateTime.now().millisecondsSinceEpoch;
  final file = File(p.join(folder.path, _dbName));
  await file.rename('${file.path}.locked-$n');
}
