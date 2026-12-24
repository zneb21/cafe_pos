part of 'database.dart';

/// What is left on the held account `h`: paid in, less what orders took,
/// plus what refunds put back.
const _heldLeft =
    '((SELECT COALESCE(SUM(m.amount), 0) FROM held_moves m '
    'WHERE m.held_id = h.id) '
    '- (SELECT COALESCE(SUM(p.amount), 0) FROM payments p '
    "WHERE p.method_id = 'held:' || h.id) "
    '+ (SELECT COALESCE(SUM(r.amount), 0) FROM refunds r '
    "WHERE r.method_id = 'held:' || h.id))";

/// Vouchers, store credit and deposits.
extension HeldRecords on PosDatabase {
  /// Accounts with something left (or all of them), newest first.
  Future<List<HeldAccount>> heldAccountList({
    HeldKind? kind,
    String? customerId,
    String? id,
    bool withEmpty = false,
  }) async {
    final where = [
      if (kind != null) "h.kind = '${kind.name}'",
      if (customerId != null) 'h.customer_id = ?',
      if (id != null) 'h.id = ?',
      if (!withEmpty) '$_heldLeft > 0',
    ];
    final rows =
        await customSelect(
          'SELECT h.*, $_heldLeft AS balance FROM held_accounts h '
          '${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')} '}'
          'ORDER BY JULIANDAY(h.created_at) DESC, h.id',
          variables: [
            if (customerId != null) Variable(customerId),
            if (id != null) Variable(id),
          ],
        ).get();
    return [
      for (final r in rows)
        HeldAccount(
          id: r.read<String>('id'),
          kind: HeldKind.values.byName(r.read<String>('kind')),
          name: r.read<String>('name'),
          code: r.read<String?>('code'),
          customerId: r.read<String?>('customer_id'),
          createdAt: r.read<DateTime>('created_at').toLocal(),
          balance: Money(r.read<int>('balance')),
        ),
    ];
  }

  Future<HeldAccount?> heldAccount(String id) async =>
      (await heldAccountList(id: id, withEmpty: true)).firstOrNull;

  /// Finds a voucher by the code written on it, however it is typed.
  Future<HeldAccount?> voucherByCode(String code) async {
    final clean = code.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
    final row =
        await (select(heldAccounts)
          ..where((h) => h.code.equals(clean))).getSingleOrNull();
    return row == null ? null : heldAccount(row.id);
  }

  /// Opens an account, with its first money when there is some.
  Future<void> openHeld(HeldAccount account, {HeldMove? first}) =>
      transaction(() async {
        await into(heldAccounts).insert(
          HeldAccountsCompanion.insert(
            id: account.id,
            kind: account.kind.name,
            name: account.name,
            code: Value(account.code),
            customerId: Value(account.customerId),
            createdAt: account.createdAt,
          ),
        );
        if (first != null) await moveHeld(first);
      });

  /// Money in or back out. Refuses to give back more than is left.
  Future<void> moveHeld(HeldMove m) => transaction(() async {
    await into(heldMoves).insert(
      HeldMovesCompanion.insert(
        id: m.id,
        heldId: m.heldId,
        at: m.at,
        amount: m.amount.centavos,
        methodId: m.method.id,
        methodName: m.method.name,
        methodKind: m.method.kind.name,
        feeBasisPoints: Value(m.method.feeBasisPoints),
        reference: Value(m.reference),
        reason: Value(m.reason),
        staffId: Value(m.staffId),
        verified: Value(m.verified),
      ),
    );
    if (m.amount.isNegative) await _checkHeld({m.heldId});
  });

  /// Adds store credit to a customer, on the account they already have.
  Future<void> addCredit(Customer customer, HeldMove move) =>
      transaction(() async {
        final existing =
            (await heldAccountList(
              kind: HeldKind.credit,
              customerId: customer.id,
              withEmpty: true,
            )).firstOrNull;
        if (existing == null) {
          return openHeld(
            HeldAccount(
              id: move.heldId,
              kind: HeldKind.credit,
              name: customer.name,
              customerId: customer.id,
              createdAt: move.at,
            ),
            first: move,
          );
        }
        return moveHeld(
          HeldMove(
            id: move.id,
            heldId: existing.id,
            at: move.at,
            amount: move.amount,
            method: move.method,
            reference: move.reference,
            reason: move.reason,
            staffId: move.staffId,
          ),
        );
      });

  /// Throws, and so undoes the whole transaction, if more was used than
  /// there is.
  Future<void> _checkHeld(Set<String> ids) async {
    for (final id in ids) {
      final account = await heldAccount(id);
      if (account == null) throw StateError('There is no such account');
      if (account.balance.isNegative) {
        throw StateError(
          'There is not enough left on this ${account.kind.label.toLowerCase()}',
        );
      }
    }
  }

  /// Money that came in or went back between [start] and [end].
  Future<List<HeldMove>> heldMovesBetween(DateTime start, DateTime end) async {
    final rows =
        await (select(heldMoves)
              ..where((m) => m.at.isBetweenValues(start, end))
              ..orderBy([(m) => OrderingTerm(expression: m.at)]))
            .get();
    return [for (final r in rows) _heldMove(r)];
  }

  /// The history of one account, newest first.
  Future<List<HeldMove>> movesOfHeld(String id) async {
    final rows =
        await (select(heldMoves)
              ..where((m) => m.heldId.equals(id))
              ..orderBy([(m) => OrderingTerm.desc(m.at)]))
            .get();
    return [for (final r in rows) _heldMove(r)];
  }

  static HeldMove _heldMove(HeldMoveRow r) => HeldMove(
    id: r.id,
    heldId: r.heldId,
    at: r.at.toLocal(),
    amount: Money(r.amount),
    method: PaymentMethod(
      id: r.methodId,
      name: r.methodName,
      kind: PaymentKind.values.byName(r.methodKind),
      feeBasisPoints: r.feeBasisPoints,
    ),
    reference: r.reference,
    reason: r.reason,
    staffId: r.staffId,
    verified: r.verified,
  );

  /// Everything held at [when]: received, not yet earned.
  Future<Money> heldAt(DateTime when) async {
    final row =
        await customSelect(
          'SELECT (SELECT COALESCE(SUM(amount), 0) FROM held_moves '
          'WHERE JULIANDAY(at) < JULIANDAY(?1)) '
          '- (SELECT COALESCE(SUM(amount), 0) FROM payments '
          "WHERE method_id > 'held:' AND method_id < 'held;' "
          'AND JULIANDAY(at) < JULIANDAY(?1)) '
          '+ (SELECT COALESCE(SUM(amount), 0) FROM refunds '
          "WHERE method_id > 'held:' AND method_id < 'held;' "
          'AND JULIANDAY(at) < JULIANDAY(?1)) AS held',
          variables: [Variable(when.toUtc().toIso8601String())],
        ).getSingle();
    return Money(row.read<int>('held'));
  }
}
