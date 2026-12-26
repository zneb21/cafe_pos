// The web app's storage, in a real browser. SQLite has to be beside this
// file first:
//   cp web/sqlite3.wasm test/
// On Windows Flutter also needs its CanvasKit there:
//   cp -r <flutter>/bin/cache/flutter_web_sdk/canvaskit test/
//   flutter test --platform chrome test/browser_test.dart
@TestOn('browser')
library;

import 'dart:async';
import 'dart:io' show Directory;
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:drift/drift.dart' show ApplyInterceptor, driftRuntimeOptions;
import 'package:drift/wasm.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_pos/data/device/browser_files.dart';
import 'package:nahum_pos/data/device/browser_records.dart';
import 'package:nahum_pos/data/device/browser_store.dart';
import 'package:nahum_pos/data/device/device_web.dart';
import 'package:nahum_pos/data/photo_store.dart';
import 'package:nahum_pos/data/providers.dart';
import 'package:nahum_pos/data/store/protection.dart';
import 'package:nahum_pos/data/store/store.dart';
import 'package:nahum_pos/features/backup/backup_service.dart';
import 'package:sqlite3/wasm.dart';
import 'package:web/web.dart' show window;

const _code = 'ABCD-EFGH-JKMN-PQRS-TVWX';
final _day = DateTime(2026, 12, 10);

void main() {
  late Directory folder;
  late PosDatabase db;
  late Protection protection;
  late PhotoStore photos;
  late ProviderContainer container;
  var stopped = 0;

  BackupService backups() => container.read(backupServiceProvider);

  /// What a page opened right now would find.
  Future<T> afterReload<T>(Future<T> Function(PosDatabase db) look) async {
    final records = await BrowserRecords.load(
      await BrowserStore.open(),
      onStopped: () {},
    );
    return withCopy(records.bytes!, (copy) async {
      final kept = PosDatabase(copy);
      try {
        expect(await kept.isSound(), isTrue);
        return await look(kept);
      } finally {
        await kept.close();
      }
    });
  }

  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    folder = await openDevice(onStopped: () => stopped++);
    (:db, :protection) = await openStore(folder);
    photos = await PhotoStore.open();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        protectionProvider.overrideWithValue(protection),
        photoStoreProvider.overrideWithValue(photos),
      ],
    );
  });

  test('a change is kept as soon as it is answered', () async {
    await db.openDay(_day, const Money.pesos(500));
    await afterReload((kept) async {
      expect((await kept.day(_day))!.float, 50000);
    });
  });

  test('a change that was not finished is not there at all', () async {
    final half = Completer<void>();
    final goOn = Completer<void>();
    final change = db.transaction(() async {
      for (var i = 0; i < 300; i++) {
        await db.setState('half.$i', 'x' * 2000);
      }
      half.complete();
      await goOn.future;
      throw StateError('The power went out');
    });
    final failed = expectLater(change, throwsStateError);
    await half.future;
    await afterReload((kept) async {
      expect(await kept.state('half.1'), isNull);
    });
    goOn.complete();
    await failed;
    await afterReload((kept) async {
      expect(await kept.state('half.1'), isNull);
      expect(await kept.day(_day), isNotNull);
    });
  });

  test('many changes at once are all kept', () async {
    await Future.wait([
      for (var i = 0; i < 200; i++) db.setState('many.$i', '$i' * 100),
    ]);
    await afterReload((kept) async {
      for (var i = 0; i < 200; i++) {
        expect(await kept.state('many.$i'), '$i' * 100);
      }
    });
  });

  test('records that shrink are kept too', () async {
    await db.customStatement("DELETE FROM app_state WHERE key LIKE 'many.%'");
    await db.customStatement('VACUUM');
    await afterReload((kept) async {
      expect(await kept.state('many.1'), isNull);
      expect(await kept.day(_day), isNotNull);
    });
  });

  test('files and the key are kept', () async {
    final name = await photos.save('pay-1', Uint8List.fromList([7, 8, 9]));
    await protection.useCode(_code);
    final files = await BrowserFiles.open(await BrowserStore.open());
    final other = PhotoStore(files.createDirectory(photos.directory.path));
    expect(await other.names(), [name]);
    expect(await other.read(name), [7, 8, 9]);
    final key = files.createFile('${folder.path}/cafe_nahum.key');
    expect(await key.length(), 32);
    final again = await Protection.load(folder);
    expect(again.hasKey, isTrue);
    expect(await again.isCode(_code), isTrue);
    await photos.delete(name);
    expect(await photos.names(), isEmpty);
  });

  test('a backup brings everything back', () async {
    await photos.save('pay-2', Uint8List.fromList([4, 5]));
    final bytes = await backups().create();
    await db.setState('later', 'yes');
    await photos.save('pay-3', Uint8List.fromList([6]));

    await backups().restore(await backups().open(bytes));
    expect(await db.state('later'), isNull);
    expect((await db.day(_day))!.float, 50000);
    expect(await photos.names(), hasLength(1));
    await afterReload((kept) async {
      expect(await kept.state('later'), isNull);
    });
    // What was here before is kept beside the daily backups.
    final kept = await container.refresh(automaticBackupsProvider.future);
    expect(kept.single.path, endsWith('-before-restore.zip'));
    expect(kept.single.lengthSync(), greaterThan(1000));
  });

  test('a locked backup from a Windows computer opens here', () async {
    final bytes =
        (await (await window.fetch('fixtures/from_windows.zip'.toJS).toDart)
                .arrayBuffer()
                .toDart)
            .toDart
            .asUint8List();
    await expectLater(backups().open(bytes), throwsA(isA<WrongCode>()));
    await backups().restore(await backups().open(bytes, code: _code));
    expect((await db.day(_day))!.float, 75000);
    expect(await photos.read((await photos.names()).single), [1, 2, 3]);
  });

  test('practising touches nothing that is kept', () async {
    final practice = PosDatabase(await memoryStore());
    await practice.setState('practice', 'yes');
    await practice.close();
    await afterReload((kept) async {
      expect(await kept.state('practice'), isNull);
    });
  });

  group('when the browser', () {
    late BrowserStore store;
    late PosDatabase other;

    // Works on its own copy of the saved records.
    setUp(() async {
      store = await BrowserStore.open();
      final records = await BrowserRecords.load(
        store,
        onStopped: () => stopped++,
      );
      final sqlite = await WasmSqlite3.loadFromUrlString('sqlite3.wasm');
      sqlite.registerVirtualFileSystem(records);
      final raw = sqlite.open(BrowserRecords.path, vfs: records.name);
      other = PosDatabase(
        WasmDatabase.opened(raw).interceptWith(WaitUntilSaved(records, raw)),
      );
      addTearDown(() => sqlite.unregisterVirtualFileSystem(records));
    });

    test('drops the connection, saving goes on', () async {
      await other.setState('before', 'yes');
      store.drop();
      await other.setState('after', 'yes');
      expect(stopped, 0);
      await afterReload((kept) async {
        expect(await kept.state('after'), 'yes');
      });
      await other.close();
    });

    test('refuses to save, the change fails and nothing follows', () async {
      await other.setState('fine', 'yes');
      store
        ..refuse = true
        ..drop();
      await expectLater(other.setState('lost', 'yes'), throwsA(anything));
      expect(stopped, 1);
      await expectLater(other.setState('next', 'yes'), throwsA(anything));
      await afterReload((kept) async {
        expect(await kept.state('fine'), 'yes');
        expect(await kept.state('lost'), isNull);
      });
    });
  });
}
