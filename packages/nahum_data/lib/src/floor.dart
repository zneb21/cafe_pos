part of 'database.dart';

/// The floor plan and who is seated.
extension Floor on PosDatabase {
  /// Adds a table at the end of its area, or updates one.
  Future<void> saveTable(CafeTable t) => transaction(() async {
    final existing =
        await (select(cafeTables)
          ..where((r) => r.id.equals(t.id))).getSingleOrNull();
    final position =
        existing?.position ??
        (await (selectOnly(cafeTables)..addColumns([
                  cafeTables.position.max(),
                ])).map((r) => r.read(cafeTables.position.max())).getSingle() ??
                -1) +
            1;
    await into(cafeTables).insertOnConflictUpdate(
      CafeTablesCompanion.insert(
        id: t.id,
        name: t.name,
        area: t.area.name,
        seats: t.seats,
        minimumSpend: Value(t.minimumSpend?.centavos),
        position: position,
        active: const Value(true),
      ),
    );
  });

  /// Takes a table off the floor plan. Refused while guests are seated.
  Future<void> removeTable(String id) => transaction(() async {
    if (await openSessionAt(id) != null) {
      throw StateError('Clear the table before removing it');
    }
    await (update(cafeTables)..where(
      (t) => t.id.equals(id),
    )).write(const CafeTablesCompanion(active: Value(false)));
  });

  /// The floor plan, area by area, in the order tables were added.
  Future<List<CafeTable>> cafeTablesList() async {
    final rows =
        await (select(cafeTables)
              ..where((t) => t.active)
              ..orderBy([(t) => OrderingTerm(expression: t.position)]))
            .get();
    final tables = [for (final r in rows) _table(r)];
    tables.sort((a, b) => a.area.index.compareTo(b.area.index));
    return tables;
  }

  CafeTable _table(CafeTableRow r) => CafeTable(
    id: r.id,
    name: r.name,
    area: TableArea.values.byName(r.area),
    seats: r.seats,
    minimumSpend: r.minimumSpend == null ? null : Money(r.minimumSpend!),
  );

  TableSession _session(TableSessionRow r) => TableSession(
    id: r.id,
    tableId: r.tableId,
    startedAt: r.startedAt,
    endedAt: r.endedAt,
  );

  Future<TableSession?> openSessionAt(String tableId) async {
    final row =
        await (select(tableSessions)..where(
          (s) => s.tableId.equals(tableId) & s.endedAt.isNull(),
        )).getSingleOrNull();
    return row == null ? null : _session(row);
  }

  /// Seats guests at a free table.
  Future<TableSession> seat(String sessionId, String tableId, DateTime at) =>
      transaction(() async {
        if (await openSessionAt(tableId) != null) {
          throw StateError('Someone is already seated there');
        }
        await into(tableSessions).insert(
          TableSessionsCompanion.insert(
            id: sessionId,
            tableId: tableId,
            startedAt: at,
          ),
        );
        return TableSession(id: sessionId, tableId: tableId, startedAt: at);
      });

  /// Clears a table: the guests have left.
  Future<void> endSession(String sessionId, DateTime at) =>
      (update(tableSessions)..where(
        (s) => s.id.equals(sessionId),
      )).write(TableSessionsCompanion(endedAt: Value(at)));

  /// Moves seated guests and their orders to a free table.
  Future<void> moveSession(String sessionId, String toTableId) =>
      transaction(() async {
        final s =
            await (select(tableSessions)
              ..where((r) => r.id.equals(sessionId))).getSingle();
        if (await openSessionAt(toTableId) != null) {
          throw StateError('Someone is already seated there');
        }
        await (update(orders)..where(
          (o) =>
              o.tableId.equals(s.tableId) &
              o.createdAt.isBiggerOrEqualValue(s.startedAt),
        )).write(OrdersCompanion(tableId: Value(toTableId)));
        await (update(tableSessions)..where(
          (r) => r.id.equals(sessionId),
        )).write(TableSessionsCompanion(tableId: Value(toTableId)));
      });

  /// Every table with whoever is seated there and what they ordered.
  Future<List<TableStatus>> tableStatuses() async {
    final tables = await cafeTablesList();
    final sessions = {
      for (final r
          in await (select(tableSessions)
            ..where((s) => s.endedAt.isNull())).get())
        r.tableId: _session(r),
    };
    final seatedOrders =
        sessions.isEmpty
            ? const <Order>[]
            : await _load(
              (o) =>
                  o.tableId.isInQuery(
                    selectOnly(tableSessions)
                      ..addColumns([tableSessions.tableId])
                      ..where(tableSessions.endedAt.isNull()),
                  ) &
                  o.voidReason.isNull() &
                  o.createdAt.isBiggerOrEqualValue(
                    sessions.values
                        .map((s) => s.startedAt)
                        .reduce((a, b) => a.isBefore(b) ? a : b),
                  ),
            );
    return [
      for (final t in tables)
        TableStatus(
          table: t,
          session: sessions[t.id],
          orders: [
            if (sessions[t.id] case final s?)
              for (final o in seatedOrders)
                if (o.tableId == t.id && !o.createdAt.isBefore(s.startedAt)) o,
          ]..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
        ),
    ];
  }
}
