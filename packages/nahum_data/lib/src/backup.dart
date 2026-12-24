part of 'database.dart';

/// Copying the whole database out and back in.
extension BackupRecords on PosDatabase {
  /// How many orders are saved, to describe a backup.
  Future<int> orderCount() async {
    final count = orders.id.count();
    return (await (selectOnly(orders)..addColumns([count])).getSingle()).read(
          count,
        ) ??
        0;
  }

  /// Whether SQLite finds the file sound.
  Future<bool> isSound() async {
    final rows = await customSelect('PRAGMA integrity_check').get();
    return rows.length == 1 && rows.single.data.values.first == 'ok';
  }

  /// Writes a consistent copy of the whole database to [path].
  Future<void> copyTo(String path) => customStatement('VACUUM INTO ?', [path]);

  /// Replaces everything in this database with what is in [source], a
  /// backup opened (and so upgraded) as its own database. What belongs to
  /// this device ("device." state) stays, except the order being built.
  /// [photosPending] notes, in the same step, that the restored photos
  /// still have to be put in place.
  Future<void> replaceWith(
    PosDatabase source, {
    bool photosPending = false,
  }) async {
    final mine =
        await (select(appState)..where((s) => s.key.like('device.%'))).get();
    // Foreign keys can only be switched off outside a transaction.
    await customStatement('PRAGMA foreign_keys = OFF');
    try {
      await transaction(() async {
        for (final table in allTables) {
          final name = table.actualTableName;
          await customStatement('DELETE FROM "$name"');
          final rows = await source.customSelect('SELECT * FROM "$name"').get();
          for (final row in rows) {
            final cols = row.data.keys.toList();
            await customInsert(
              'INSERT INTO "$name" (${cols.map((c) => '"$c"').join(', ')}) '
              'VALUES (${List.filled(cols.length, '?').join(', ')})',
              variables: [for (final c in cols) Variable(row.data[c])],
            );
          }
        }
        await (delete(appState)..where((s) => s.key.like('device.%'))).go();
        for (final s in mine) {
          if (s.key != PosDatabase.draftKey) await setState(s.key, s.value);
        }
        if (photosPending) await setState(PosDatabase.photosPendingKey, 'true');
      });
    } finally {
      await customStatement('PRAGMA foreign_keys = ON');
    }
  }
}
