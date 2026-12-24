import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_pos/data/photo_store.dart';
import 'package:nahum_pos/data/problem_log.dart';
import 'package:nahum_pos/data/providers.dart';
import 'package:nahum_pos/data/store/key_guard.dart';
import 'package:nahum_pos/data/store/open_store.dart';
import 'package:nahum_pos/data/store/protection.dart';
import 'package:nahum_pos/features/backup/backup_service.dart';
import 'package:nahum_pos/features/recovery/recovery.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'register_flow_test.dart' show openMenu;
import 'staff_test.dart' show typePin;
import 'support.dart';

const code = TestPos.code;
const wrongCode = 'ZZZZ-EFGH-JKMN-PQRS-TVWX';
const wide = Size(1440, 900);

/// Encrypts the database on every computer the tests run on.
class _Guard extends PrivateFolderGuard {
  const _Guard();

  @override
  bool get encryptsDatabase => true;
}

/// A device: its own records, photos, key and backups folder.
class _Device {
  _Device(this.temp, String name)
    : folder = Directory('${temp.path}/$name')..createSync(),
      db = PosDatabase(NativeDatabase.memory()),
      protection = Protection.inMemory() {
    photos = PhotoStore(Directory('${folder.path}/photos')..createSync());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        protectionProvider.overrideWithValue(protection),
        photoStoreProvider.overrideWithValue(photos),
        autoBackupFolderProvider.overrideWith(
          (ref) async => Directory('${folder.path}/auto'),
        ),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
  }

  final Directory temp;
  final Directory folder;
  final PosDatabase db;
  final Protection protection;
  late final PhotoStore photos;
  late final ProviderContainer container;

  BackupService get backups => container.read(backupServiceProvider);
  Future<List<File>> automatic() =>
      container.refresh(automaticBackupsProvider.future);
}

void main() {
  late Directory temp;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    temp = await Directory.systemTemp.createTemp('nahum-protect');
  });
  tearDown(() => temp.delete(recursive: true));

  group('the recovery code', () {
    test('is easy to copy by hand and hard to guess', () {
      final codes = {for (var i = 0; i < 200; i++) Protection.newCode()};
      expect(codes, hasLength(200));
      for (final c in codes) {
        expect(c, matches(RegExp(r'^([0-9A-HJKMNP-TV-Z]{4}-){4}\w{4}$')));
      }
    });

    test('forgives how it is typed, but not a different code', () async {
      final p = Protection.inMemory();
      expect(await p.isCode(code), isFalse);
      await p.useCode('ABCD-0011-JKMN-PQRS-TVWX');
      expect(await p.isCode(' abcd oOiL jkmn pqrs tvwx'), isTrue);
      expect(await p.isCode(wrongCode), isFalse);
      await p.useCode(code);
      expect(await p.isCode('ABCD-0011-JKMN-PQRS-TVWX'), isFalse);
    });

    test('brings back a key that was lost or damaged', () async {
      final first = await Protection.load(temp, guard: const _Guard());
      await first.createKey();
      await first.useCode(code);
      final key = await first.databaseKey();
      File('${temp.path}/cafe_nahum.key').writeAsBytesSync([1, 2, 3]);

      final next = await Protection.load(temp, guard: const _Guard());
      expect(next.hasKey, isFalse);
      await expectLater(next.recoverKey(wrongCode), throwsA(isA<WrongCode>()));
      await next.recoverKey(code);
      expect(await next.databaseKey(), key);
      final again = await Protection.load(temp, guard: const _Guard());
      expect(await again.databaseKey(), key);
    });

    test('Windows keeps the key unreadable in its file', () {
      const guard = WindowsKeyGuard();
      final key = Uint8List.fromList(List.generate(32, (i) => i));
      final guarded = guard.protect(key);
      expect(guarded, isNot(containsAllInOrder(key)));
      expect(guard.unprotect(guarded), key);
      guarded[guarded.length - 1] ^= 1;
      expect(() => guard.unprotect(guarded), throwsA(anything));
    }, skip: !Platform.isWindows);
  });

  group('the database file', () {
    final day = DateTime(2026, 12, 11);
    File file() => File('${temp.path}/cafe_nahum.sqlite');

    Future<Protection> guardWithCode() async {
      final p = await Protection.load(temp, guard: const _Guard());
      if (!p.hasKey) await p.createKey();
      await p.useCode(code);
      return p;
    }

    Future<void> plainDatabase() async {
      final db = PosDatabase(NativeDatabase(file()));
      await db.openDay(day, const Money.pesos(750));
      await db.close();
    }

    test('stays plain until there is a code, then is encrypted', () async {
      await plainDatabase();
      var store = await openStore(
        temp,
        protection: await Protection.load(temp, guard: const _Guard()),
      );
      expect((await store.db.day(day))!.float, 75000);
      await store.db.close();
      expect(await isPlainDatabase(file()), isTrue);

      store = await openStore(temp, protection: await guardWithCode());
      expect((await store.db.day(day))!.float, 75000);
      await store.db.openDay(DateTime(2026, 12, 12), Money.zero);
      await store.db.close();
      expect(await isPlainDatabase(file()), isFalse);
      expect(File('${file().path}.plain').existsSync(), isFalse);

      store = await openStore(
        temp,
        protection: await Protection.load(temp, guard: const _Guard()),
      );
      expect(await store.db.day(DateTime(2026, 12, 12)), isNotNull);
      await store.db.close();
    });

    test('asks for the code when the key is gone', () async {
      await plainDatabase();
      final p = await guardWithCode();
      await (await openStore(temp, protection: p)).db.close();
      File('${temp.path}/cafe_nahum.key').deleteSync();

      final StoreLocked locked;
      try {
        await openStore(
          temp,
          protection: await Protection.load(temp, guard: const _Guard()),
        );
        fail('should be locked');
      } on StoreLocked catch (e) {
        locked = e;
      }
      await locked.protection.recoverKey(code);
      final store = await openStore(temp, protection: locked.protection);
      expect((await store.db.day(day))!.float, 75000);
      await store.db.close();
    });

    test('goes back to the original if stopped mid-way', () async {
      await plainDatabase();
      file().renameSync('${file().path}.plain');
      final store = await openStore(temp, protection: await guardWithCode());
      expect((await store.db.day(day))!.float, 75000);
      await store.db.close();
    });

    test('is copied before an update changes it', () async {
      await plainDatabase();
      // As schema 11 left it: no indexes and no stored totals.
      final raw = sql.sqlite3.open(file().path);
      for (final r in raw.select(
        "SELECT name FROM sqlite_master WHERE type = 'index' "
        'AND sql IS NOT NULL',
      )) {
        raw.execute('DROP INDEX ${r['name']}');
      }
      for (final c in ['gross', 'total', 'vat', 'channel']) {
        raw.execute('ALTER TABLE orders DROP COLUMN $c');
      }
      for (final table in [
        'shift_breaks',
        'shifts',
        'book_loans',
        'shelf_items',
        'cakes',
        'held_moves',
        'held_accounts',
        'stamps',
        'customers',
        'deliveries',
        'stock_movements',
        'add_on_parts',
        'recipe_lines',
        'ingredients',
        'suppliers',
      ]) {
        raw.execute('DROP TABLE $table');
      }
      for (final c in ['net', 'used', 'cost']) {
        raw.execute('ALTER TABLE order_lines DROP COLUMN $c');
      }
      raw.execute('PRAGMA user_version = 11');
      raw.close();
      final store = await openStore(
        temp,
        protection: await Protection.load(temp, guard: const _Guard()),
      );
      expect(await store.db.day(day), isNotNull);
      await store.db.close();
      final copy = sql.sqlite3.open(
        '${temp.path}/before_upgrades/schema-0011.sqlite',
      );
      expect(copy.userVersion, 11);
      copy.close();
    });

    test('a backup of an encrypted one opens on another device', () async {
      await plainDatabase();
      final p = await guardWithCode();
      final store = await openStore(temp, protection: p);
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(store.db),
          protectionProvider.overrideWithValue(p),
          photoStoreProvider.overrideWithValue(
            PhotoStore(Directory('${temp.path}/none')),
          ),
        ],
      );
      addTearDown(container.dispose);
      final bytes = await container.read(backupServiceProvider).create();
      await store.db.close();

      final other = _Device(temp, 'other');
      await other.backups.restore(await other.backups.open(bytes, code: code));
      expect((await other.db.day(day))!.float, 75000);
    });
  });

  group('locked backups', () {
    test(
      'need the code elsewhere, which then becomes that device\'s',
      () async {
        final a = _Device(temp, 'a');
        await a.protection.useCode(code);
        await a.db.openDay(DateTime(2026, 12, 10), const Money.pesos(1));
        await a.photos.fileFor('p.jpg').writeAsBytes([5]);
        final bytes = await a.backups.create();

        // On its own device no code is asked for.
        expect((await a.backups.open(bytes)).info.photos, 1);

        final b = _Device(temp, 'b');
        await expectLater(b.backups.open(bytes), throwsA(isA<WrongCode>()));
        await expectLater(
          b.backups.open(bytes, code: wrongCode),
          throwsA(isA<WrongCode>()),
        );
        await b.backups.restore(await b.backups.open(bytes, code: code));
        expect(await b.db.day(DateTime(2026, 12, 10)), isNotNull);
        expect(await b.photos.names(), ['p.jpg']);
        expect(await b.protection.isCode(code), isTrue);
      },
    );

    test('a changed byte is noticed', () async {
      final a = _Device(temp, 'a');
      await a.protection.useCode(code);
      final bytes = await a.backups.create();
      final out = Archive();
      for (final f in ZipDecoder().decodeBytes(bytes).files) {
        final content = Uint8List.fromList(f.content);
        if (f.name == 'backup.locked') content[content.length ~/ 2] ^= 1;
        out.addFile(ArchiveFile.bytes(f.name, content));
      }
      await expectLater(
        a.backups.open(ZipEncoder().encodeBytes(out)),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('making a code locks the copies already here', () async {
      final a = _Device(temp, 'a');
      await a.db.openDay(DateTime(2026, 12, 10), const Money.pesos(1));
      await a.backups.saveAutomatic();
      final old = await (await a.automatic()).single.readAsBytes();
      await a.container.read(recoveryActionsProvider).setCode(code);

      final b = _Device(temp, 'b');
      Future<Uint8List> file() async =>
          (await a.automatic()).single.readAsBytes();
      await expectLater(
        b.backups.open(await file()),
        throwsA(isA<WrongCode>()),
      );
      expect((await b.backups.open(await file(), code: code)).info.orders, 0);
      // One saved elsewhere before the code still opens as it is.
      expect((await b.backups.open(old)).info.orders, 0);

      // A newer code takes over the copies here.
      await a.container.read(recoveryActionsProvider).setCode(wrongCode);
      await expectLater(
        b.backups.open(await file(), code: code),
        throwsA(isA<WrongCode>()),
      );
      await b.backups.open(await file(), code: wrongCode);
    });

    test('a second folder gets each one, and says when it cannot', () async {
      final a = _Device(temp, 'a');
      final usb = Directory('${temp.path}/usb')..createSync();
      await a.backups.setSecondFolder(usb.path);
      expect(usb.listSync(), hasLength(1));
      usb.deleteSync(recursive: true);
      expect(await a.backups.saveAutomatic(), isNotNull);
      final status = await a.container.read(backupStatusProvider.future);
      expect(status.secondFailed, isTrue);
      expect(status.error, isNull);
    });
  });

  test('the problem list never repeats what was being saved', () {
    final db = sql.sqlite3.openInMemory()
      ..execute('CREATE TABLE t(name TEXT UNIQUE)');
    addTearDown(db.close);
    db.execute("INSERT INTO t VALUES ('Lola Remedios')");
    try {
      db.execute("INSERT INTO t VALUES ('Lola Remedios')");
      fail('should be refused');
    } catch (e) {
      expect('$e', contains('Remedios'));
      expect(ProblemLog.describe(e), isNot(contains('Remedios')));
    }
  });

  group('signing in', () {
    testWidgets('five wrong PINs start a wait that a restart does not end', (
      tester,
    ) async {
      final pos = TestPos();
      await pos.pump(tester, wide);
      await openMenu(tester, 'Lock');
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        await typePin(tester, 'PIN', '9999');
        await tester.tap(find.text('Sign in'));
        await tester.pumpAndSettle();
      }
      expect(find.textContaining('Try again in 0:'), findsOneWidget);
      await typePin(tester, 'PIN', TestPos.pin);
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Hi, Mara!'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(pos.app(locked: true));
      await tester.pumpAndSettle();
      expect(find.textContaining('Try again in 0:'), findsOneWidget);

      pos.now = pos.now.add(const Duration(seconds: 31));
      await tester.pump(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      await typePin(tester, 'PIN', TestPos.pin);
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Pasta'), findsWidgets);
    });

    testWidgets('a forgotten owner PIN is set again with the code', (
      tester,
    ) async {
      final pos = TestPos();
      await pos.pump(tester, wide);
      await openMenu(tester, 'Lock');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Forgot your PIN?'));
      await tester.pumpAndSettle();
      final field = find.widgetWithText(TextField, 'Recovery code');
      await tester.enterText(field, wrongCode);
      await typePin(tester, 'New PIN (4 to 6 digits)', '7777');
      await typePin(tester, 'New PIN again', '7777');
      await tester.tap(find.text('Set the new PIN'));
      await tester.pumpAndSettle();
      expect(find.textContaining('not the recovery code'), findsOneWidget);
      await tester.enterText(field, code.toLowerCase());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Set the new PIN'));
      await tester.pumpAndSettle();
      expect(find.text('Pasta'), findsWidgets);
      expect((await pos.db.staffPin('owner'))!.matches('7777'), isTrue);
    });

    testWidgets('an older register is offered a code, and can wait', (
      tester,
    ) async {
      final pos = TestPos(hasCode: false);
      await pos.pump(tester, wide);
      expect(find.text('Your recovery code'), findsOneWidget);
      await tester.ensureVisible(find.text('Ask me next week'));
      await tester.tap(find.text('Ask me next week'));
      await tester.pumpAndSettle();
      expect(find.text('Pasta'), findsWidgets);
    });
  });
}
