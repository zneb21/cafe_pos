import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_pos/app.dart';
import 'package:nahum_pos/data/file_access.dart';
import 'package:nahum_pos/data/photo_store.dart';
import 'package:nahum_pos/data/providers.dart';
import 'package:nahum_pos/data/receipt_camera.dart';
import 'package:nahum_pos/data/store/protection.dart';
import 'package:nahum_pos/features/backup/backup_service.dart';
import 'package:nahum_pos/features/practice/practice_host.dart';
import 'package:nahum_pos/features/staff/staff_providers.dart';
import 'package:nahum_pos/features/shell/new_version.dart';

/// Keeps photos in memory so widget tests need no real file access.
class MemoryPhotoStore extends PhotoStore {
  MemoryPhotoStore() : super(Directory('memory-photos'));

  final files = <String, Uint8List>{};

  @override
  Future<String> save(String paymentId, Uint8List bytes) async {
    final name = '$paymentId-${files.length + 1}.jpg';
    files[name] = bytes;
    return name;
  }

  @override
  Future<void> delete(String fileName) async => files.remove(fileName);

  @override
  Future<List<String>> names() async => files.keys.toList();

  @override
  Future<Uint8List> read(String fileName) async => files[fileName]!;

  Map<String, Uint8List>? _staged;

  @override
  Future<void> stage(Map<String, Uint8List> photos) async => _staged = photos;

  @override
  Future<void> useStaged() async {
    if (_staged == null) return;
    files
      ..clear()
      ..addAll(_staged!);
    _staged = null;
  }

  @override
  Future<void> discardStaged() async => _staged = null;
}

/// Files "saved" and the file the owner will "pick" next.
class FakeFileAccess implements FileAccess {
  final saved = <String, Uint8List>{};
  ({String name, Uint8List bytes})? next;

  String? folder;

  @override
  bool get canPickFolder => true;

  @override
  Future<String?> pickFolder() async => folder;

  @override
  Future<bool> save(
    String fileName,
    Uint8List bytes, {
    String? mimeType,
  }) async {
    saved[fileName] = bytes;
    return true;
  }

  @override
  Future<({String name, Uint8List bytes})?> open({
    List<String>? extensions,
  }) async => next;
}

class FakeCamera implements ReceiptCamera {
  FakeCamera({this.usesCamera = true});

  @override
  final bool usesCamera;
  int shots = 0;

  @override
  Future<Uint8List?> take({int maxSide = 1600}) async {
    shots++;
    return Uint8List.fromList([shots]);
  }
}

/// Taps [digits] on the passcode screen; the last one sends them.
Future<void> typeCode(WidgetTester tester, String digits) async {
  for (final d in digits.split('')) {
    await tester.tap(find.byKey(ValueKey('digit-$d')));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// A register on a fresh in-memory database.
class TestPos {
  TestPos({
    DateTime? now,
    this.openDay = true,
    this.signedIn = const StaffMember(
      id: 'owner',
      name: 'Mara',
      role: StaffRole.owner,
    ),
    this.addStaff = true,
    this.setupDone = true,
    this.hasCode = true,
    this.newHere = false,
  }) : now = now ?? DateTime(2026, 12, 11, 14) {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  }

  /// The register's clock; tests may move it.
  DateTime now;

  /// Open today before the register shows, as on a normal shift.
  final bool openDay;

  /// Who is signed in at the start (PIN 1234), or null for the lock screen.
  final StaffMember? signedIn;

  /// Save [signedIn] as staff first. False for a brand-new install.
  final bool addStaff;

  /// First-run setup already finished, as on a café's normal day.
  final bool setupDone;

  /// The owner has made a recovery code. False for an older register.
  final bool hasCode;

  /// They have never seen the register, so the short tour shows.
  final bool newHere;

  static const pin = '1234';

  /// The recovery code of a register that is set up.
  static const code = 'ABCD-EFGH-JKMN-PQRS-TVWX';

  Protection protection = Protection.inMemory();
  final db = PosDatabase(NativeDatabase.memory());
  final photos = MemoryPhotoStore();
  final camera = FakeCamera();
  final files = FakeFileAccess();

  /// Automatic backups go here; null until a test asks for them.
  Directory? backupFolder;

  Future<void> pump(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(db.close);
    if (addStaff && signedIn != null) {
      await db.addStaff(signedIn!, PinHash.create(pin));
      if (!newHere) await db.setState('tour.${signedIn!.id}', 'seen');
    }
    if (setupDone && hasCode) await protection.useCode(code);
    if (setupDone) {
      await db.saveCafeSettings(const CafeSettings(setupDone: true));
    }
    if (openDay && await db.day(db.businessDay.dateOf(now)) == null) {
      await db.openDay(db.businessDay.dateOf(now), const Money.pesos(1000));
    }
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
  }

  /// The app on this register's data; a new one each time, like a restart.
  /// Set to true when a newer version has been fetched.
  final newVersion = ValueNotifier(false);
  int updated = 0;

  Widget app({bool locked = false}) => PracticeHost(
    key: UniqueKey(),
    db: db,
    protection: protection,
    photos: photos,
    practicePhotos: () async => MemoryPhotoStore(),
    clock: () => now,
    shared: [
      newVersionProvider.overrideWithValue(newVersion),
      useNewVersionProvider.overrideWithValue(() async => updated++),
      receiptCameraProvider.overrideWithValue(camera),
      clockProvider.overrideWithValue(() => now),
    ],
    realOnly: [
      initialStaffProvider.overrideWithValue(locked ? null : signedIn),
      fileAccessProvider.overrideWithValue(files),
      autoBackupFolderProvider.overrideWith((ref) async => backupFolder),
    ],
    child: NahumPosApp(now: () => now),
  );
}
