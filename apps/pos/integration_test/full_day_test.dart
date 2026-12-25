// A whole day on the device itself, with real files, a real key and real
// encryption, in a folder of its own. The café's records are not touched.
//
//   flutter test integration_test -d windows
//   flutter test integration_test -d <an Android device>
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_pos/app.dart';
import 'package:nahum_pos/data/file_access.dart';
import 'package:nahum_pos/data/photo_store.dart';
import 'package:nahum_pos/data/store/open_store.dart';
import 'package:nahum_pos/features/backup/backup_service.dart';
import 'package:nahum_pos/features/practice/practice_host.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

/// Stands in for the system's own save and open windows, which a test
/// cannot press.
class _Files implements FileAccess {
  Uint8List? saved;

  @override
  bool get canPickFolder => false;

  @override
  Future<String?> pickFolder() async => null;

  @override
  Future<bool> save(String name, Uint8List bytes, {String? mimeType}) async {
    saved = bytes;
    return true;
  }

  @override
  Future<({String name, Uint8List bytes})?> open({
    List<String>? extensions,
  }) async => (name: 'backup.zip', bytes: saved!);
}

/// One device: a folder with its own records, key, photos and backups.
class _Device {
  _Device(this.folder, this.files);

  final Directory folder;
  final _Files files;
  late PosDatabase db;

  File get database => File(p.join(folder.path, 'cafe_nahum.sqlite'));

  /// Starts the app the way main.dart does.
  Future<void> start(WidgetTester tester) async {
    final store = await openStore(folder);
    db = store.db;
    final photos = PhotoStore(Directory(p.join(folder.path, 'photos')));
    await photos.directory.create(recursive: true);
    await finishRestoringPhotos(db, photos);
    await tester.pumpWidget(
      PracticeHost(
        key: UniqueKey(),
        db: db,
        protection: store.protection,
        photos: photos,
        practicePhotos: () async =>
            PhotoStore(await folder.createTemp('practice')),
        realOnly: [
          fileAccessProvider.overrideWithValue(files),
          autoBackupFolderProvider.overrideWith(
            (ref) async => Directory(p.join(folder.path, 'backups')),
          ),
        ],
        child: const NahumPosApp(),
      ),
    );
  }

  /// Closes the app, as when the device turns off between two sales.
  Future<void> stop(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await db.close();
  }
}

/// Real files and a real database take their own time.
Future<void> _wait(WidgetTester tester, Finder finder) async {
  final end = DateTime.now().add(const Duration(seconds: 60));
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) {
      final seen = find.byType(Text).evaluate().map((e) => e.widget as Text);
      fail('Never saw $finder. On screen: ${seen.map((t) => t.data).toList()}');
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _wait(tester, finder);
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) =>
    _tap(tester, find.text(text));

Future<void> _type(WidgetTester tester, String field, String value) async {
  final finder = find.widgetWithText(TextField, field);
  await _wait(tester, finder);
  await tester.ensureVisible(finder.first);
  await tester.enterText(finder.first, value);
  await tester.pumpAndSettle();
}

Future<void> _menu(WidgetTester tester, String entry) async {
  await _tap(tester, find.byTooltip('Menu'));
  await _tapText(tester, entry);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('set up, sell, close, back up, and move to a new device', (
    tester,
  ) async {
    final temp = await getTemporaryDirectory();
    sqlite3.tempDirectory = temp.path;
    final base = await temp.createTemp('nahum-full-day');
    addTearDown(() async {
      try {
        await base.delete(recursive: true);
      } on FileSystemException {
        // Still open when a test stopped half-way. It is a temporary folder.
      }
    });
    final files = _Files();
    final first = _Device(
      await Directory('${base.path}/first').create(),
      files,
    );
    await first.start(tester);

    // Setting up.
    await _type(tester, 'Your name', 'Mara');
    await _type(tester, 'PIN (4 to 6 digits)', '2580');
    await _type(tester, 'PIN again', '2580');
    await _tapText(tester, 'Start using Café Nahum');
    await _tapText(tester, 'Save and continue');
    final paper = find.byKey(const ValueKey('recovery-code'));
    await _wait(tester, paper);
    final code = tester.widget<SelectableText>(paper).data!;
    await _type(
      tester,
      'Last 4 characters, from your paper',
      code.split('-').last,
    );
    await _tapText(tester, 'I wrote it down');
    await _wait(tester, find.text('Payment QR codes'));
    await _tapText(tester, 'Continue');
    await _wait(tester, find.text('Staff'));
    await _tapText(tester, 'Continue');
    await _tapText(tester, 'Start selling');
    await _type(tester, 'Starting cash', '1000');
    await _tapText(tester, 'Open the day');
    await _tapText(tester, 'Skip');

    // A sale, and its number in the booklet.
    await _tap(
      tester,
      find.bySemanticsLabel(RegExp('^Add Nahum Latte, Iced 16oz')),
    );
    // On a phone the order is one tap away.
    final view = find.textContaining('View order');
    if (view.evaluate().isNotEmpty) await _tap(tester, view);
    await _tapText(tester, 'Pay  ·  ₱175.00');
    await _tapText(tester, 'Exact');
    await _tapText(tester, 'Complete sale');
    await _tapText(tester, 'Write the receipt');
    await _type(tester, 'Booklet receipt number', '0451');
    await _tapText(tester, 'Written, save the number');
    await _wait(tester, find.byTooltip('Menu'));

    // The device turns off. Next time the records are encrypted, and the
    // sale is there.
    await first.stop(tester);
    expect(await isPlainDatabase(first.database), isTrue);
    await first.start(tester);
    await _wait(tester, find.text('Hi, Mara!'));
    expect(await isPlainDatabase(first.database), isFalse);
    await _type(tester, 'PIN', '2580');
    await _tapText(tester, 'Sign in');

    // Closing the day.
    await _menu(tester, 'Close the day');
    final count = find.widgetWithText(TextField, 'Cash counted');
    while (count.evaluate().isEmpty) {
      await _tapText(tester, 'Next');
    }
    await tester.enterText(count, '1175');
    await tester.pumpAndSettle();
    await _tapText(tester, 'See the result');
    expect(find.text('The drawer matches the sales.'), findsOneWidget);
    await _tapText(tester, 'Close the day');
    await _wait(tester, find.text('Nahum 1:7'));
    await _tapText(tester, 'Done');
    final day = first.db.businessDay.dateOf(DateTime.now());
    expect((await first.db.day(day))!.closedAt, isNotNull);
    final kept = await Directory(
      '${first.folder.path}/backups',
    ).list().toList();
    expect(kept, hasLength(1));

    // The report, then a copy to keep elsewhere.
    await _tapText(tester, 'Open the menu');
    expect(find.text('Expenses'), findsNothing);
    await _tapText(tester, 'Reports');
    await _wait(tester, find.text('₱175.00'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tapText(tester, 'Open the menu');
    await _tapText(tester, 'Backups');
    await _tapText(tester, 'Back up now');
    final saving = DateTime.now().add(const Duration(seconds: 60));
    while (files.saved == null && DateTime.now().isBefore(saving)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(files.saved, isNotNull);
    final sold = (await first.db.ordersOn(day)).single;
    await first.stop(tester);

    // A new device, with only that file and the code on paper.
    final second = _Device(
      await Directory('${base.path}/second').create(),
      files,
    );
    await second.start(tester);
    await _tapText(tester, 'Moving here? Restore a backup');
    await _wait(tester, find.text('This backup is locked'));
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      code,
    );
    await tester.pumpAndSettle();
    await _tapText(tester, 'Unlock');
    await _tapText(tester, 'Replace and restore');
    await _wait(tester, find.text('Hi, Mara!'));
    final moved = (await second.db.ordersOn(day)).single;
    expect(moved.id, sold.id);
    expect(moved.total, const Money.pesos(175));
    expect(await second.db.receiptNumberOf(moved.id), '0451');
    expect((await second.db.day(day))!.closedAt, isNotNull);
    await _type(tester, 'PIN', '2580');
    await _tapText(tester, 'Sign in');
    await second.stop(tester);
  });
}
