part of 'database.dart';

/// The activity log.
extension Activity on PosDatabase {
  Future<void> addAudit(AuditEntry e) => into(auditLog).insert(
    AuditLogCompanion.insert(
      at: e.at,
      action: e.action.name,
      detail: e.detail,
      staffId: Value(e.staffId),
      orderId: Value(e.orderId),
      amount: Value(e.amount?.centavos),
    ),
  );

  /// The activity log for one business day, newest first.
  Future<List<AuditEntry>> auditLogOn(DateTime date) async {
    final rows =
        await (select(auditLog)
              ..where(
                (a) => a.at.isBetweenValues(
                  businessDay.startOf(date),
                  businessDay.endOf(date),
                ),
              )
              ..orderBy([
                (a) => OrderingTerm(expression: a.at, mode: OrderingMode.desc),
                (a) => OrderingTerm(expression: a.id, mode: OrderingMode.desc),
              ]))
            .get();
    return [
      for (final a in rows)
        AuditEntry(
          at: a.at,
          action: AuditAction.values.byName(a.action),
          detail: a.detail,
          staffId: a.staffId,
          orderId: a.orderId,
          amount: a.amount == null ? null : Money(a.amount!),
        ),
    ];
  }
}
