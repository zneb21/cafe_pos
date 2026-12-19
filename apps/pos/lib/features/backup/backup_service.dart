import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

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

  /// Replaces everything on this device with the backup. A copy of what
  /// was here is kept with the automatic backups first, just in case.
  Future<void> restore(Uint8List bytes) async {
    final (:info, :archive) = _open(bytes);
    await saveAutomatic(note: 'before-restore');

    final temp = await Directory.systemTemp.createTemp('nahum-restore');
    try {
      final file = File(p.join(temp.path, _dbEntry));
      await file.writeAsBytes(archive.findFile(_dbEntry)!.content, flush: true);
      // Opening it brings an older backup up to this app's version.
      final source = PosDatabase(NativeDatabase(file));
      try {
        await _db.replaceWith(source);
      } finally {
        await source.close();
      }
    } finally {
      await temp.delete(recursive: true);
    }

    await _ref.read(photoStoreProvider).replaceAll({
      for (final f in archive.files)
        if (f.isFile && f.name.startsWith(_photosFolder))
          f.name.substring(_photosFolder.length): f.content,
    });

    _reloadEverything();
    await _ref
        .read(auditProvider)
        .record(AuditAction.dataRestored, 'Backup from ${info['createdAt']}');
    // Whoever restored signs in again, against the restored staff list.
    _ref.read(currentStaffProvider.notifier).lock();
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
      ..invalidate(expensesProvider)
      ..invalidate(activityLogProvider)
      ..invalidate(automaticBackupsProvider);
  }

  /// Saves a backup in the app's own folder and keeps the latest
  /// [keepAutomaticBackups]. Never stops what triggered it.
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
      final all = await _automatic(folder);
      for (final old in all.skip(keepAutomaticBackups)) {
        await old.delete();
      }
      _ref.invalidate(automaticBackupsProvider);
      return file;
    } catch (_) {
      return null;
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
