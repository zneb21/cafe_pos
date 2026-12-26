import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_ui/nahum_ui.dart';
import 'package:path/path.dart' as p;

import '../../common/format.dart';
import '../../data/file_access.dart';
import '../../data/problem_log.dart';
import '../../data/providers.dart';
import '../recovery/recovery.dart';
import 'backup_service.dart';
import 'restore_flow.dart';

/// Backing up the café's records and putting them back, all on the
/// device or a drive the owner chooses. Nothing goes online.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _run(Future<void> Function() work) async {
    setState(() => _busy = true);
    try {
      await work();
    } on BackupFormatException catch (e) {
      _say(e.message);
    } catch (e, s) {
      ProblemLog.add(e, s);
      _say('That did not work. Nothing was changed.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _backUpNow() => _run(() async {
    final bytes = await ref.read(backupServiceProvider).create();
    final now = ref.read(clockProvider)();
    final name =
        'cafe-nahum-backup-${now.year}-${_two(now.month)}-${_two(now.day)}.zip';
    final saved = await ref
        .read(fileAccessProvider)
        .save(name, bytes, mimeType: 'application/zip');
    if (saved) {
      await ref.read(backupServiceProvider).copied();
      _say('Backup saved as $name.');
    }
  });

  Future<void> _restoreFromFile() async {
    final file = await ref
        .read(fileAccessProvider)
        .open(extensions: const ['zip']);
    if (file != null && mounted) await _confirmAndRestore(file.bytes);
  }

  Future<void> _saveCopy(File f) => _run(() async {
    final saved = await ref
        .read(fileAccessProvider)
        .save(
          p.basename(f.path),
          await f.readAsBytes(),
          mimeType: 'application/zip',
        );
    if (saved) {
      await ref.read(backupServiceProvider).copied();
      _say('Copy saved.');
    }
  });

  Future<void> _confirmAndRestore(Uint8List bytes) async {
    // Restoring signs everyone out, which closes this screen.
    await restoreBackup(
      context,
      ref,
      bytes,
      whileRestoring: (work) async {
        setState(() => _busy = true);
        try {
          await work();
        } finally {
          if (mounted) setState(() => _busy = false);
        }
      },
    );
  }

  Future<void> _chooseSecondFolder() async {
    final path = await ref.read(fileAccessProvider).pickFolder();
    if (path == null) return;
    await _run(() => ref.read(backupServiceProvider).setSecondFolder(path));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final status = ref.watch(backupStatusProvider).value;
    final automatic = ref.watch(automaticBackupsProvider).value ?? const [];
    final muted = text.bodyMedium!.copyWith(color: scheme.onSurfaceVariant);
    return Scaffold(
      appBar: AppBar(title: const Text('Backups')),
      body: AbsorbPointer(
        absorbing: _busy,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(NahumSpace.md),
              children: [
                if (_busy) const LinearProgressIndicator(),
                Text('Keep a copy somewhere safe', style: text.titleLarge),
                const SizedBox(height: NahumSpace.xs),
                Text(
                  'One file holds every order, payment, receipt photo, the '
                  'menu, staff and settings. Save it to a USB drive, an SD '
                  'card or another device once a week. To move the café to a '
                  'new phone or computer, install the app there and restore '
                  'this file.',
                  style: muted,
                ),
                if (status != null) ...[
                  const SizedBox(height: NahumSpace.sm),
                  Text(
                    status.copiedAt == null
                        ? 'No copy has been saved off this device yet.'
                        : 'Last copy saved '
                              '${formatDay(status.copiedAt!)}, '
                              '${formatTime(status.copiedAt!)}.',
                    style: text.bodyMedium!.copyWith(
                      color: status.copyIsDue(ref.watch(clockProvider)())
                          ? scheme.error
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: NahumSpace.sm),
                Text(
                  ref.watch(hasRecoveryCodeProvider)
                      ? 'Backups are locked. To open one on another device you '
                            'need the recovery code you wrote down.'
                      : 'Backups are not locked: anyone with the file can read '
                            'customer names and IDs. Make a recovery code in '
                            'Settings to lock them.',
                  style: muted,
                ),
                const SizedBox(height: NahumSpace.md),
                Wrap(
                  spacing: NahumSpace.sm,
                  runSpacing: NahumSpace.sm,
                  children: [
                    FilledButton.icon(
                      onPressed: _backUpNow,
                      icon: const Icon(Icons.save_alt),
                      label: const Text('Back up now'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _restoreFromFile,
                      icon: const Icon(Icons.settings_backup_restore),
                      label: const Text('Restore from a file'),
                    ),
                  ],
                ),
                const SizedBox(height: NahumSpace.xl),
                Text('Automatic backups', style: text.titleLarge),
                const SizedBox(height: NahumSpace.xs),
                Text(
                  'Made on this device each time the day is closed. The '
                  'latest $keepAutomaticBackups are kept. They are lost if '
                  '${kIsWeb ? 'the browser\'s data is cleared or the app is '
                            'removed from the Home Screen' : 'the device is'}, '
                  'so save a copy elsewhere too.',
                  style: muted,
                ),
                if (status?.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: NahumSpace.sm),
                    child: Text(
                      'The latest automatic backup failed. Check that the '
                      'device has free space, then use "Back up now".',
                      style: text.bodyMedium!.copyWith(color: scheme.error),
                    ),
                  ),
                if (ref.watch(fileAccessProvider).canPickFolder) ...[
                  const SizedBox(height: NahumSpace.sm),
                  Text(
                    status?.secondFolder == null
                        ? 'You can also keep each one in a second folder, '
                              'such as a USB drive that stays plugged in.'
                        : 'Also kept in ${status!.secondFolder}',
                    style: muted,
                  ),
                  if (status?.secondFailed ?? false)
                    Text(
                      'The latest one did not reach that folder. Check that '
                      'the drive is plugged in.',
                      style: text.bodyMedium!.copyWith(color: scheme.error),
                    ),
                  Wrap(
                    spacing: NahumSpace.xs,
                    children: [
                      TextButton(
                        onPressed: _chooseSecondFolder,
                        child: Text(
                          status?.secondFolder == null
                              ? 'Choose a second folder'
                              : 'Change folder',
                        ),
                      ),
                      if (status?.secondFolder != null)
                        TextButton(
                          onPressed: () => _run(
                            () => ref
                                .read(backupServiceProvider)
                                .setSecondFolder(null),
                          ),
                          child: const Text('Stop'),
                        ),
                    ],
                  ),
                ],
                if (automatic.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: NahumSpace.md),
                    child: Text('None yet.', style: text.bodyLarge),
                  ),
                for (final f in automatic)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(_describe(p.basename(f.path))),
                    subtitle: Text(
                      '${(f.lengthSync() / 1024 / 1024).toStringAsFixed(1)} MB',
                    ),
                    trailing: Wrap(
                      spacing: NahumSpace.xs,
                      children: [
                        IconButton(
                          tooltip: 'Save a copy',
                          onPressed: () => _saveCopy(f),
                          icon: const Icon(Icons.save_alt),
                        ),
                        TextButton(
                          onPressed: () async =>
                              _confirmAndRestore(await f.readAsBytes()),
                          child: const Text('Restore'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _two(int n) => n.toString().padLeft(2, '0');

/// "cafe-nahum-2026-12-18-221500-daily.zip" → "Fri, Dec 18, 10:15 PM".
String _describe(String name) {
  final m = RegExp(
    r'(\d{4})-(\d{2})-(\d{2})-(\d{2})(\d{2})(\d{2})-([a-z-]+)\.zip$',
  ).firstMatch(name);
  if (m == null) return name;
  final at = DateTime(
    int.parse(m[1]!),
    int.parse(m[2]!),
    int.parse(m[3]!),
    int.parse(m[4]!),
    int.parse(m[5]!),
  );
  final note = m[7] == 'before-restore' ? '  ·  before a restore' : '';
  return '${formatDay(at)}, ${formatTime(at)}$note';
}
