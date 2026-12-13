import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_pos/app.dart';
import 'package:nahum_pos/data/photo_store.dart';
import 'package:nahum_pos/data/providers.dart';
import 'package:nahum_pos/data/receipt_camera.dart';
import 'package:nahum_pos/features/staff/staff_providers.dart';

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
}

class FakeCamera implements ReceiptCamera {
  FakeCamera({this.usesCamera = true});

  @override
  final bool usesCamera;
  int shots = 0;

  @override
  Future<Uint8List?> take() async {
    shots++;
    return Uint8List.fromList([shots]);
  }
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
  }) : now = now ?? DateTime(2026, 12, 11, 14) {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  }

  final DateTime now;

  /// Open today before the register shows, as on a normal shift.
  final bool openDay;

  /// Who is signed in at the start (PIN 1234), or null for the lock screen.
  final StaffMember? signedIn;

  /// Save [signedIn] as staff first. False for a brand-new install.
  final bool addStaff;

  static const pin = '1234';
  final db = PosDatabase(NativeDatabase.memory());
  final photos = MemoryPhotoStore();
  final camera = FakeCamera();

  Future<void> pump(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(db.close);
    if (addStaff && signedIn != null) {
      await db.addStaff(signedIn!, PinHash.create(pin));
    }
    if (openDay && await db.day(db.businessDay.dateOf(now)) == null) {
      await db.openDay(db.businessDay.dateOf(now), const Money.pesos(1000));
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          photoStoreProvider.overrideWithValue(photos),
          receiptCameraProvider.overrideWithValue(camera),
          clockProvider.overrideWithValue(() => now),
          initialStaffProvider.overrideWithValue(signedIn),
        ],
        child: NahumPosApp(now: now),
      ),
    );
    await tester.pumpAndSettle();
  }
}
