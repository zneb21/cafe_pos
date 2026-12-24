import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/format.dart';
import '../../data/file_access.dart';
import '../../data/problem_log.dart';
import '../../data/store/protection.dart';
import '../recovery/recovery_code_form.dart';
import 'backup_service.dart';

/// Picks a backup file and restores it, for a new device.
Future<void> pickAndRestore(BuildContext context, WidgetRef ref) async {
  final file = await ref
      .read(fileAccessProvider)
      .open(extensions: const ['zip']);
  if (file == null || !context.mounted) return;
  await restoreBackup(context, ref, file.bytes);
}

/// Unlocks [bytes], shows what the backup holds, asks, and only then
/// replaces what is on this device.
Future<void> restoreBackup(
  BuildContext context,
  WidgetRef ref,
  Uint8List bytes, {
  Future<void> Function(Future<void> Function() work)? whileRestoring,
}) async {
  final service = ref.read(backupServiceProvider);
  final messenger = ScaffoldMessenger.of(context);
  void say(String message) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  try {
    OpenBackup? backup;
    try {
      backup = await service.open(bytes);
    } on WrongCode {
      if (!context.mounted) return;
      backup = await showDialog<OpenBackup>(
        context: context,
        builder: (_) =>
            _CodeDialog(open: (code) => service.open(bytes, code: code)),
      );
    }
    if (backup == null || !context.mounted) return;
    final opened = backup;
    final info = opened.info;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore this backup?'),
        content: Text(
          'Made ${formatDay(info.createdAt)}, ${formatTime(info.createdAt)}: '
          '${info.orders} orders and ${info.photos} receipt photos.\n\n'
          'Everything on this device is replaced with the backup. What is '
          'here now is kept first with the automatic backups, so it can be '
          'brought back. Everyone signs in again afterwards.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Replace and restore'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    Future<void> work() => service.restore(opened);
    await (whileRestoring == null ? work() : whileRestoring(work));
  } on BackupFormatException catch (e) {
    say(e.message);
  } catch (e, s) {
    ProblemLog.add(e, s);
    say('That did not work. Nothing was changed.');
  }
}

/// Asks for the recovery code of a backup from another device.
class _CodeDialog extends StatefulWidget {
  const _CodeDialog({required this.open});

  final Future<OpenBackup> Function(String code) open;

  @override
  State<_CodeDialog> createState() => _CodeDialogState();
}

class _CodeDialogState extends State<_CodeDialog> {
  final _code = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    if (_busy || !CodeField.complete(_code.text)) return;
    setState(() => _busy = true);
    String error;
    try {
      final backup = await widget.open(_code.text);
      if (mounted) Navigator.pop(context, backup);
      return;
    } on WrongCode {
      error = 'That code does not open this backup.';
    } on BackupFormatException catch (e) {
      error = e.message;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('This backup is locked'),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'It was made on another device. Type the recovery code that was '
            'written down for it.',
          ),
          const SizedBox(height: 16),
          CodeField(
            controller: _code,
            errorText: _error,
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: (_) => _open(),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: CodeField.complete(_code.text) && !_busy ? _open : null,
        child: const Text('Unlock'),
      ),
    ],
  );
}
