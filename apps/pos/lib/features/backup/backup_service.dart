import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../data/photo_store.dart';
import '../../data/providers.dart';
import '../audit/audit.dart';
import '../day/day_providers.dart';
import '../expenses/expense_providers.dart';
import '../order_refresh.dart';
import '../register/menu_provider.dart';
import '../settings/settings_providers.dart';
import '../staff/staff_providers.dart';

/// A backup is one .zip file: the whole database and every receipt photo.
const _dbEntry = 'cafe_nahum.db';
const _infoEntry = 'backup.json';
const _photosFolder = 'photos/';
const backupKind = 'cafe-nahum-backup';

/// How many automatic daily backups are kept on the device.
const keepAutomaticBackups = 14;

/// Finishes a restore that was stopped after the records were replaced
/// but before the photos were.
Future<void> finishRestoringPhotos(PosDatabase db, PhotoStore photos) async {
  if (await db.state(PosDatabase.photosPendingKey) == null) return;
  await photos.useStaged();
  await db.setState(PosDatabase.photosPendingKey, null);
}

/// How the last backups went, for Settings and the end of the day.
final class BackupStatus {
  const BackupStatus({this.savedAt, this.error, this.copiedAt});

  /// The last automatic backup on this device.
  final DateTime? savedAt;

  /// Why the latest automatic backup failed; null if it worked.
  final String? error;

  /// The last time a copy was saved somewhere the owner chose.
  final DateTime? copiedAt;

  static const savedKey = 'device.backupSavedAt';
  static const errorKey = 'device.backupError';
  static const copiedKey = 'device.backupCopiedAt';

  /// Whether it is time to keep a copy off this device again.
  bool copyIsDue(DateTime now) =>
      copiedAt == null || now.difference(copiedAt!).inDays >= 7;
}

final backupStatusProvider = FutureProvider<BackupStatus>((ref) async {
  final db = ref.watch(databaseProvider);
  DateTime? at(String? s) => s == null ? null : DateTime.tryParse(s);
  return BackupStatus(
    savedAt: at(await db.state(BackupStatus.savedKey)),
    error: await db.state(BackupStatus.errorKey),
    copiedAt: at(await db.state(BackupStatus.copiedKey)),
  );
});

/// Where automatic backups are kept; null turns them off (tests).
final autoBackupFolderProvider = FutureProvider<Directory?>((ref) async {
  final base = await getApplicationSupportDirectory();
  return Directory(p.join(base.path, 'backups'));
});

final backupServiceProvider = Provider<BackupService>(BackupService.new);

/// Something wrong with a file chosen for restoring.
class BackupFormatException implements Exception {
  BackupFormatException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// What a backup file holds, read before anything is replaced.
final class BackupInfo {
  const BackupInfo({
    required this.createdAt,
    required this.orders,
    required this.photos,
  });

  final DateTime createdAt;
  final int orders;
  final int photos;
}

class BackupService {
  BackupService(this._ref);

  final Ref _ref;

  PosDatabase get _db => _ref.read(databaseProvider);

  /// The whole café's records as one backup file.
  Future<Uint8List> create() async {
    final temp = await Directory.systemTemp.createTemp('nahum-backup');
    try {
      final copy = p.join(temp.path, _dbEntry);
      await _db.copyTo(copy);
      final photos = _ref.read(photoStoreProvider);
      final names = await photos.names();
      final archive = Archive()
        ..addFile(
          ArchiveFile.bytes(
            _infoEntry,
            utf8.encode(
              jsonEncode({
                'kind': backupKind,
                'createdAt': _ref.read(clockProvider)().toIso8601String(),
                'schema': _db.schemaVersion,
                'orders': await _db.orderCount(),
                'photos': names.length,
              }),
            ),
          ),
        )
        ..addFile(ArchiveFile.bytes(_dbEntry, await File(copy).readAsBytes()));
      for (final name in names) {
        archive.addFile(
          ArchiveFile.bytes('$_photosFolder$name', await photos.read(name)),
        );
      }
      return ZipEncoder().encodeBytes(archive);
    } finally {
      await temp.delete(recursive: true);
    }
  }

  /// Reads a backup's details without changing anything.
  BackupInfo inspect(Uint8List bytes) {
    final (:info, archive: _) = _open(bytes);
    return BackupInfo(
      createdAt: DateTime.parse(info['createdAt'] as String),
      orders: info['orders'] as int? ?? 0,
      photos: info['photos'] as int? ?? 0,
    );
  }

  ({Map<String, Object?> info, Archive archive}) _open(Uint8List bytes) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw BackupFormatException('This file is not a Café Nahum backup.');
    }
    final infoFile = archive.findFile(_infoEntry);
    final Object? info;
    try {
      info = infoFile == null
          ? null
          : jsonDecode(utf8.decode(infoFile.content));
    } catch (_) {
      throw BackupFormatException('This backup is damaged.');
    }
    if (info is! Map<String, Object?> || info['kind'] != backupKind) {
      throw BackupFormatException('This file is not a Café Nahum backup.');
    }
    if ((info['schema'] as int? ?? 0) > _db.schemaVersion) {
      throw BackupFormatException(
        'This backup was made by a newer version of the app. Update the app '
        'on this device first.',
      );
    }
    if (archive.findFile(_dbEntry) == null) {
      throw BackupFormatException('This backup is damaged.');
    }
    return (info: info, archive: archive);
  }

  /// Replaces everything on this device with the backup. The backup is
  /// checked and a copy of what is here is kept before anything changes;
  /// if either fails, nothing is touched.
  Future<void> restore(Uint8List bytes) async {
    final (:info, :archive) = _open(bytes);
    final photos = {
      for (final f in archive.files)
        if (f.isFile && f.name.startsWith(_photosFolder))
          f.name.substring(_photosFolder.length): f.content,
    };
    if (photos.length != (info['photos'] as int? ?? photos.length)) {
      throw BackupFormatException(
        'Some receipt photos are missing from this backup. '
        'Nothing was changed.',
      );
    }
    final store = _ref.read(photoStoreProvider);

    final temp = await Directory.systemTemp.createTemp('nahum-restore');
    try {
      final file = File(p.join(temp.path, _dbEntry));
      await file.writeAsBytes(archive.findFile(_dbEntry)!.content, flush: true);
      // Opening it brings an older backup up to this app's version.
      final source = PosDatabase(NativeDatabase(file));
      try {
        final bool sound;
        try {
          sound =
              await source.isSound() &&
              await source.orderCount() == (info['orders'] as int? ?? 0);
        } catch (_) {
          throw BackupFormatException(
            'This backup is damaged. Nothing was changed.',
          );
        }
        if (!sound) {
          throw BackupFormatException(
            'This backup is damaged. Nothing was changed.',
          );
        }
        await _keepSafetyCopy();
        await store.stage(photos);
        await _db.replaceWith(source, photosPending: true);
      } finally {
        await source.close();
      }
    } catch (_) {
      if (await _db.state(PosDatabase.photosPendingKey) == null) {
        await store.discardStaged();
      }
      rethrow;
    } finally {
      await temp.delete(recursive: true);
    }

    await finishRestoringPhotos(_db, store);

    _reloadEverything();
    await _ref
        .read(auditProvider)
        .record(AuditAction.dataRestored, 'Backup from ${info['createdAt']}');
    // Whoever restored signs in again, against the restored staff list.
    _ref.read(currentStaffProvider.notifier).lock();
  }

  Future<void> _keepSafetyCopy() async {
    final folder = await _ref.read(autoBackupFolderProvider.future);
    if (folder == null) return;
    if (await saveAutomatic(note: 'before-restore') == null) {
      throw BackupFormatException(
        'A copy of what is on this device could not be kept first, so '
        'nothing was changed. Free up some space and try again.',
      );
    }
  }

  /// Notes that a copy was saved off this device.
  Future<void> copied() async {
    await _db.setState(
      BackupStatus.copiedKey,
      _ref.read(clockProvider)().toIso8601String(),
    );
    _ref.invalidate(backupStatusProvider);
  }

  void _reloadEverything() {
    refreshAfterOrderChange(_ref);
    _ref
      ..invalidate(menuProvider)
      ..invalidate(cafeSettingsProvider)
      ..invalidate(paymentQrsProvider)
      ..invalidate(staffListProvider)
      ..invalidate(allStaffProvider)
      ..invalidate(todayRowProvider)
      ..invalidate(lastFloatProvider)
      ..invalidate(unclosedDaysProvider)
      ..invalidate(expensesProvider)
      ..invalidate(activityLogProvider)
      ..invalidate(automaticBackupsProvider);
  }

  /// Saves a backup in the app's own folder and keeps the latest
  /// [keepAutomaticBackups] of its kind, so copies made before a restore
  /// never push out the daily ones. Never stops what triggered it; a
  /// failure is remembered and shown.
  Future<File?> saveAutomatic({String note = 'daily'}) async {
    try {
      final folder = await _ref.read(autoBackupFolderProvider.future);
      if (folder == null) return null;
      await folder.create(recursive: true);
      final now = _ref.read(clockProvider)();
      final stamp =
          '${now.year}-${_two(now.month)}-${_two(now.day)}-'
          '${_two(now.hour)}${_two(now.minute)}${_two(now.second)}';
      final file = File(p.join(folder.path, 'cafe-nahum-$stamp-$note.zip'));
      await file.writeAsBytes(await create(), flush: true);
      final sameKind = [
        for (final f in await _automatic(folder))
          if (f.path.endsWith('-$note.zip')) f,
      ];
      for (final old in sameKind.skip(keepAutomaticBackups)) {
        await old.delete();
      }
      await _db.setState(BackupStatus.savedKey, now.toIso8601String());
      await _db.setState(BackupStatus.errorKey, null);
      return file;
    } catch (e, s) {
      debugPrint('The automatic backup failed: $e\n$s');
      try {
        await _db.setState(BackupStatus.errorKey, '$e');
      } catch (_) {
        // The database itself is in trouble; the caller still hears null.
      }
      return null;
    } finally {
      _ref
        ..invalidate(automaticBackupsProvider)
        ..invalidate(backupStatusProvider);
    }
  }

  static Future<List<File>> _automatic(Directory folder) async {
    if (!await folder.exists()) return const [];
    final files = [
      await for (final f in folder.list())
        if (f is File && f.path.endsWith('.zip')) f,
    ];
    // Newest first: the names start with the date and time.
    return files
      ..sort((a, b) => p.basename(b.path).compareTo(p.basename(a.path)));
  }
}

String _two(int n) => n.toString().padLeft(2, '0');

/// The automatic backups on this device, newest first.
final automaticBackupsProvider = FutureProvider<List<File>>((ref) async {
  final folder = await ref.watch(autoBackupFolderProvider.future);
  return folder == null ? const [] : BackupService._automatic(folder);
});
