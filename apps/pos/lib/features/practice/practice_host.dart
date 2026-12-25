import 'dart:async';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../data/file_access.dart';
import '../../data/photo_store.dart';
import '../../data/problem_log.dart';
import '../../data/providers.dart';
import '../../data/store/protection.dart';
import '../backup/backup_service.dart';
import '../recovery/recovery.dart';
import '../staff/staff_providers.dart';
import 'practice.dart';

/// Practice ends by itself after this long without a touch, so nobody
/// comes back to the counter and sells into it by mistake.
const practiceQuiet = Duration(minutes: 15);

/// Runs the app on the café's records, or for a while on a practice copy
/// that is only ever in memory. The two never share a database, a photo
/// folder, a key or a backup.
class PracticeHost extends StatefulWidget {
  const PracticeHost({
    super.key,
    required this.db,
    required this.protection,
    required this.photos,
    required this.practicePhotos,
    required this.child,
    this.shared = const [],
    this.realOnly = const [],
    this.clock = DateTime.now,
  });

  final PosDatabase db;
  final Protection protection;
  final PhotoStore photos;

  /// Makes an empty place for pictures taken while practising.
  final Future<PhotoStore> Function() practicePhotos;
  final Widget child;

  /// Overrides for both, and for the real records only. For tests.
  final List<Override> shared;
  final List<Override> realOnly;
  final DateTime Function() clock;

  @override
  State<PracticeHost> createState() => _PracticeHostState();
}

class _Practice {
  _Practice(this.db, this.photos, this.who, this.since);

  final PosDatabase db;
  final PhotoStore photos;

  /// Who is practising, as they are on the real staff list.
  final StaffMember who;
  final DateTime since;
}

class _PracticeHostState extends State<PracticeHost> {
  _Practice? _now;
  Timer? _quiet;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    _quiet?.cancel();
    if (_now case final p?) unawaited(_clear(p));
    super.dispose();
  }

  void _onPointer(PointerEvent event) {
    if (_now == null || event is! PointerDownEvent) return;
    _quiet?.cancel();
    _quiet = Timer(practiceQuiet, _leave);
  }

  Future<void> _start(StaffMember who) async {
    if (_now != null || _starting) return;
    _starting = true;
    try {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final db = PosDatabase(NativeDatabase.memory());
      final photos = await widget.practicePhotos();
      final at = widget.clock();
      await fillPractice(
        from: widget.db,
        fromPhotos: widget.photos,
        to: db,
        toPhotos: photos,
        who: who,
        now: at,
      );
      await _note(who, 'Started practising');
      if (!mounted) return;
      _quiet = Timer(practiceQuiet, _leave);
      setState(() => _now = _Practice(db, photos, who, at));
    } finally {
      _starting = false;
    }
  }

  Future<void> _leave() async {
    final p = _now;
    if (p == null) return;
    _quiet?.cancel();
    setState(() => _now = null);
    // The owner can see that orders were rung up in practice, not sold.
    try {
      final made = await p.db.orderCount() - practiceOrders;
      final minutes = widget.clock().difference(p.since).inMinutes;
      await _note(
        p.who,
        'Stopped practising after ${minutes == 1 ? '1 minute' : '$minutes minutes'}, '
        '${made == 1 ? '1 practice order' : '$made practice orders'}',
      );
    } catch (e, s) {
      ProblemLog.add(e, s);
    }
    await _clear(p);
  }

  Future<void> _note(StaffMember who, String what) => widget.db.addAudit(
    AuditEntry(
      at: widget.clock(),
      action: AuditAction.practised,
      detail: what,
      staffId: who.id,
    ),
  );

  static Future<void> _clear(_Practice p) async {
    try {
      for (final name in await p.photos.names()) {
        await p.photos.delete(name);
      }
      await p.db.close();
    } catch (e, s) {
      ProblemLog.add(e, s);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _now;
    if (p == null) {
      return ProviderScope(
        key: const ValueKey('real'),
        overrides: [
          databaseProvider.overrideWithValue(widget.db),
          protectionProvider.overrideWithValue(widget.protection),
          photoStoreProvider.overrideWithValue(widget.photos),
          practiceProvider.overrideWithValue(PracticeMode.off(_start)),
          ...widget.shared,
          ...widget.realOnly,
        ],
        child: widget.child,
      );
    }
    return ProviderScope(
      key: const ValueKey('practice'),
      overrides: [
        databaseProvider.overrideWithValue(p.db),
        photoStoreProvider.overrideWithValue(p.photos),
        practiceProvider.overrideWithValue(PracticeMode.on(_leave)),
        initialStaffProvider.overrideWithValue(p.who),
        // Nothing here may reach the café's key, backups or files.
        protectionProvider.overrideWithValue(Protection.inMemory()),
        autoBackupFolderProvider.overrideWith((ref) async => null),
        offerCodeProvider.overrideWith((ref) async => false),
        fileAccessProvider.overrideWithValue(const _PracticeFiles()),
        ...widget.shared,
      ],
      child: widget.child,
    );
  }
}

/// Files saved while practising say so in their name.
class _PracticeFiles extends DeviceFileAccess {
  const _PracticeFiles();

  @override
  Future<bool> save(String fileName, Uint8List bytes, {String? mimeType}) =>
      super.save('PRACTICE-$fileName', bytes, mimeType: mimeType);
}
