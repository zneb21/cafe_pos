part of 'database.dart';

/// The time clock.
extension ShiftRecords on PosDatabase {
  /// Shifts that began between [start] and [end], latest first.
  Future<List<Shift>> shiftsBetween(DateTime start, DateTime end) => _shifts(
    (s) =>
        s.startedAt.isBiggerOrEqualValue(start) &
        s.startedAt.isSmallerThanValue(end),
  );

  /// Everyone at work now.
  Future<List<Shift>> openShifts() => _shifts((s) => s.endedAt.isNull());

  Future<List<Shift>> _shifts(
    Expression<bool> Function($ShiftsTable) where,
  ) async {
    final rows =
        await (select(shifts)
              ..where(where)
              ..orderBy([(s) => OrderingTerm.desc(s.startedAt)]))
            .get();
    final breaks = <String, List<ShiftBreak>>{};
    for (final b
        in await (select(shiftBreaks)
              ..where((b) => b.shiftId.isIn(rows.map((r) => r.id)))
              ..orderBy([(b) => OrderingTerm(expression: b.startedAt)]))
            .get()) {
      breaks.putIfAbsent(b.shiftId, () => []).add((
        start: b.startedAt.toLocal(),
        end: b.endedAt?.toLocal(),
      ));
    }
    return [
      for (final r in rows)
        Shift(
          id: r.id,
          staffId: r.staffId,
          start: r.startedAt.toLocal(),
          end: r.endedAt?.toLocal(),
          breaks: breaks[r.id] ?? const [],
        ),
    ];
  }

  /// Saves [shift] with its breaks. A person has one open shift at most.
  Future<void> saveShift(Shift shift) => transaction(() async {
    if (shift.isOpen) {
      final open = [
        for (final s in await openShifts())
          if (s.staffId == shift.staffId && s.id != shift.id) s,
      ];
      if (open.isNotEmpty) throw StateError('They are already clocked in');
    }
    await into(shifts).insertOnConflictUpdate(
      ShiftsCompanion.insert(
        id: shift.id,
        staffId: shift.staffId,
        startedAt: shift.start,
        endedAt: Value(shift.end),
      ),
    );
    await (delete(shiftBreaks)..where((b) => b.shiftId.equals(shift.id))).go();
    for (final b in shift.breaks) {
      await into(shiftBreaks).insert(
        ShiftBreaksCompanion.insert(
          shiftId: shift.id,
          startedAt: b.start,
          endedAt: Value(b.end),
        ),
      );
    }
  });

  Future<void> removeShift(String id) =>
      (delete(shifts)..where((s) => s.id.equals(id))).go();
}
