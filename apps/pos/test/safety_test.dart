import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_pos/data/photo_store.dart';
import 'package:nahum_pos/data/providers.dart';
import 'package:nahum_pos/data/store/protection.dart';
import 'package:nahum_pos/features/backup/backup_service.dart';
import 'package:nahum_pos/features/register/cart.dart';
import 'package:nahum_pos/features/register/cart_draft.dart';
import 'package:nahum_pos/features/staff/staff_gate.dart';

import 'order_flow_test.dart' show addCarbonara, payWith;
import 'register_flow_test.dart' show openMenu;
import 'support.dart';

const wide = Size(1440, 900);
final yesterday = DateTime(2026, 12, 10);

/// Takes the app off the screen, as if it was stopped, and starts it again
/// on the same data.
Future<void> restart(WidgetTester tester, TestPos pos) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(pos.app());
  await tester.pumpAndSettle();
}

void main() {
  group('a day that was never closed', () {
    testWidgets('is counted and closed before today opens', (tester) async {
      final pos = TestPos(openDay: false);
      await pos.db.openDay(yesterday, const Money.pesos(800));
      await pos.pump(tester, wide);
      expect(find.text('Thu, Dec 10 was not closed'), findsOneWidget);

      await tester.tap(find.text('Close Thu, Dec 10'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Cash counted'),
        '800',
      );
      await tester.pump();
      await tester.tap(find.text('See the result'));
      await tester.pumpAndSettle();
      expect(find.text('Exactly right.'), findsOneWidget);
      await tester.tap(find.text('Close the day'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect((await pos.db.day(yesterday))!.countedCash, 80000);
      expect(find.text('Open the day'), findsOneWidget);
    });

    testWidgets('does not stop a cashier from opening today', (tester) async {
      final pos = TestPos(
        openDay: false,
        signedIn: const StaffMember(
          id: 'joy',
          name: 'Joy',
          role: StaffRole.cashier,
        ),
      );
      await pos.db.openDay(yesterday, const Money.pesos(800));
      await pos.pump(tester, wide);
      expect(find.text('Close Thu, Dec 10'), findsNothing);
      await tester.tap(find.text('Open today first'));
      await tester.pumpAndSettle();
      expect(find.text('Open the day'), findsOneWidget);
    });
  });

  testWidgets('a clock set to the past is noticed before opening', (
    tester,
  ) async {
    final pos = TestPos(openDay: false);
    await pos.db.openDay(DateTime(2026, 12, 20), Money.zero);
    await pos.pump(tester, wide);
    expect(find.textContaining('Check the date and time'), findsOneWidget);
  });

  testWidgets('at 5 AM an order in progress is not interrupted', (
    tester,
  ) async {
    final pos = TestPos(now: DateTime(2026, 12, 12, 4, 59));
    await pos.pump(tester, wide);
    await addCarbonara(tester);
    pos.now = DateTime(2026, 12, 12, 5, 1);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Pay  ·  ₱220.00'), findsOneWidget);

    // Once it is cleared, the new day asks for its starting cash.
    await tester.tap(find.text('Clear'));
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Fri, Dec 11 was not closed'), findsOneWidget);
  });

  group('the order being built', () {
    testWidgets('comes back after the app stops', (tester) async {
      final pos = TestPos();
      await pos.pump(tester, wide);
      await addCarbonara(tester, times: 2);
      await restart(tester, pos);
      expect(find.text('Pay  ·  ₱440.00'), findsOneWidget);
    });

    testWidgets('does not come back once it is sold', (tester) async {
      final pos = TestPos();
      await pos.pump(tester, wide);
      await addCarbonara(tester);
      await tester.tap(find.text('Pay  ·  ₱220.00'));
      await tester.pumpAndSettle();
      await payWith(tester, 'Cash');
      expect(await pos.db.state(PosDatabase.draftKey), isNull);
      await restart(tester, pos);
      expect(find.text('Add items to start'), findsOneWidget);
      expect(await pos.db.orderCount(), 1);
    });

    test('keeps every detail', () async {
      final db = PosDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      const v = Variant(id: 'v', name: 'Iced', price: Money.pesos(175));
      const oat = Modifier(id: 'oat', name: 'Oat', price: Money.pesos(50));
      final cart = CartState(
        customerName: 'Ana',
        type: OrderType.takeOut,
        tableId: 't1',
        vatStatus: VatStatus.nonVat,
        lines: [
          OrderLine(
            item: const MenuItem(
              id: 'latte',
              name: 'Latte',
              categoryId: 'c',
              variants: [v],
              station: Station.pastry,
            ),
            variant: v,
            modifiers: const [oat],
            quantity: 3,
            note: 'less ice',
          ),
        ],
        discount: StatutoryDiscount(
          holders: [
            DiscountHolder(
              type: SpecialDiscountType.pwd,
              idNumber: 'P-1',
              name: 'Ana',
            ),
          ],
          lineIndexes: const [0],
        ),
      );
      final text = encodeDraft(cart)!;
      final back = (await decodeDraft(text, db))!;
      expect(encodeDraft(back), text);
      expect(back.total, cart.total);
      expect(encodeDraft(const CartState()), isNull);
    });
  });

  testWidgets('Night Shift turns on at 10 PM while the app is open', (
    tester,
  ) async {
    final pos = TestPos(now: DateTime(2026, 12, 11, 21, 59));
    await pos.pump(tester, wide);
    Brightness brightness() =>
        Theme.of(tester.element(find.text('Nahum Latte'))).brightness;
    expect(brightness(), Brightness.light);
    pos.now = DateTime(2026, 12, 11, 22, 1);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);
  });

  testWidgets('typing or using another screen keeps the register unlocked', (
    tester,
  ) async {
    final pos = TestPos();
    await pos.pump(tester, wide);
    await openMenu(tester, 'Reports');
    await tester.pumpAndSettle();
    await tester.pump(idleLock - const Duration(minutes: 1));
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump(const Duration(minutes: 2));
    await tester.pumpAndSettle();
    expect(find.text('Enter the password'), findsNothing);
    await tester.pump(idleLock);
    await tester.pumpAndSettle();
    expect(find.text('Enter the password'), findsOneWidget);
  });

  group('restoring', () {
    late Directory temp;
    late PosDatabase db;
    late PhotoStore photos;
    late ProviderContainer container;

    setUp(() async {
      temp = await Directory.systemTemp.createTemp('nahum-safety');
      db = PosDatabase(NativeDatabase.memory());
      photos = PhotoStore(Directory('${temp.path}/photos'));
      await photos.directory.create();
      await photos.fileFor('old.jpg').writeAsBytes([1]);
      await db.openDay(yesterday, const Money.pesos(1));
      container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          protectionProvider.overrideWithValue(Protection.inMemory()),
          photoStoreProvider.overrideWithValue(photos),
          autoBackupFolderProvider.overrideWith(
            (ref) async => Directory('${temp.path}/auto'),
          ),
        ],
      );
    });
    tearDown(() async {
      container.dispose();
      await db.close();
      await temp.delete(recursive: true);
    });

    BackupService service() => container.read(backupServiceProvider);

    Future<Uint8List> tampered(
      Uint8List bytes,
      List<int> Function(String name, List<int> content) change,
    ) async {
      final out = Archive();
      for (final f in ZipDecoder().decodeBytes(bytes).files) {
        out.addFile(ArchiveFile.bytes(f.name, change(f.name, f.content)));
      }
      return ZipEncoder().encodeBytes(out);
    }

    test('a damaged backup changes nothing', () async {
      final good = await service().create();
      final bad = await tampered(
        good,
        (name, c) => name.endsWith('.db')
            ? [...c.take(200), ...List.filled(c.length - 200, 9)]
            : c,
      );
      await db.openDay(DateTime(2026, 12, 11), const Money.pesos(2));
      await expectLater(
        service().open(bad).then(service().restore),
        throwsA(isA<BackupFormatException>()),
      );
      expect(await db.day(DateTime(2026, 12, 11)), isNotNull);
      expect(await photos.names(), ['old.jpg']);
    });

    test('nothing changes when the safety copy cannot be kept', () async {
      final good = await service().create();
      await db.openDay(DateTime(2026, 12, 11), const Money.pesos(2));
      // A file where the folder should be makes saving fail.
      await File('${temp.path}/auto').writeAsString('in the way');
      await expectLater(
        service().open(good).then(service().restore),
        throwsA(isA<BackupFormatException>()),
      );
      expect(await db.day(DateTime(2026, 12, 11)), isNotNull);
      final status = await container.read(backupStatusProvider.future);
      expect(status.error, isNotNull);
    });

    test('a restore stopped before the photos finishes next time', () async {
      await photos.stage({
        'new.jpg': Uint8List.fromList([2]),
      });
      await db.setState(PosDatabase.photosPendingKey, 'true');
      expect(await photos.names(), ['old.jpg']);
      await finishRestoringPhotos(db, photos);
      expect(await photos.names(), ['new.jpg']);
      expect(await db.state(PosDatabase.photosPendingKey), isNull);
    });

    test('copies made before a restore never push out daily ones', () async {
      final auto = Directory('${temp.path}/auto')..createSync();
      for (var i = 10; i < 10 + keepAutomaticBackups; i++) {
        File(
          '${auto.path}/cafe-nahum-2026-11-$i-220000-daily.zip',
        ).writeAsStringSync('x');
      }
      await service().saveAutomatic(note: 'before-restore');
      final names = auto.listSync().map((f) => f.path).toList();
      expect(
        names.where((n) => n.endsWith('daily.zip')),
        hasLength(keepAutomaticBackups),
      );
      expect(names, hasLength(keepAutomaticBackups + 1));
    });
  });
}
