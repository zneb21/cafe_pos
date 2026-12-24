part of 'database.dart';

/// Cakes made to order.
extension CakeRecords on PosDatabase {
  static const _cakeSelect =
      'SELECT c.*, '
      '(SELECT o.id FROM order_lines l JOIN orders o ON o.id = l.order_id '
      "WHERE l.item_id = '${CakeOrder.itemId}' AND l.variant_id = c.id "
      'AND o.void_reason IS NULL LIMIT 1) AS order_id, '
      'COALESCE((SELECT $_heldLeft FROM held_accounts h '
      'WHERE h.id = c.held_id), 0) AS deposit FROM cakes c ';

  /// Cakes still to be picked up, soonest first.
  Future<List<CakeOrder>> openCakes() async => [
    for (final c in await _cakes('WHERE c.cancelled_at IS NULL'))
      if (c.isOpen) c,
  ];

  /// Picked up or cancelled, latest first.
  Future<List<CakeOrder>> pastCakes({int limit = 50}) async =>
      [
        for (final c in await _cakes(''))
          if (!c.isOpen) c,
      ].reversed.take(limit).toList();

  Future<CakeOrder?> cake(String id) async =>
      (await _cakes('WHERE c.id = ?', [Variable(id)])).firstOrNull;

  Future<List<CakeOrder>> _cakes(
    String where, [
    List<Variable> variables = const [],
  ]) async {
    final rows =
        await customSelect(
          '$_cakeSelect$where ORDER BY JULIANDAY(c.pickup_at), c.id',
          variables: variables,
        ).get();
    return [
      for (final r in rows)
        () {
          final c = cakes.map(r.data);
          return CakeOrder(
            id: c.id,
            createdAt: c.createdAt.toLocal(),
            name: c.name,
            customerId: c.customerId,
            phone: c.phone,
            pickupAt: c.pickupAt.toLocal(),
            details: c.details,
            dedication: c.dedication,
            price: Money(c.price),
            photo: c.photo,
            isReady: c.isReady,
            heldId: c.heldId,
            cancelledAt: c.cancelledAt?.toLocal(),
            orderId: r.read<String?>('order_id'),
            deposit: Money(r.read<int>('deposit')),
          );
        }(),
    ];
  }

  /// Adds or changes a cake order.
  Future<void> saveCake(CakeOrder c) => into(cakes).insertOnConflictUpdate(
    CakesCompanion.insert(
      id: c.id,
      createdAt: c.createdAt,
      name: c.name,
      customerId: Value(c.customerId),
      phone: Value(c.phone),
      pickupAt: c.pickupAt,
      details: c.details,
      dedication: Value(c.dedication),
      price: c.price.centavos,
      photo: Value(c.photo),
      isReady: Value(c.isReady),
      heldId: Value(c.heldId),
      cancelledAt: Value(c.cancelledAt),
    ),
  );

  /// Takes a deposit, or more of one.
  Future<void> addCakeDeposit(CakeOrder c, HeldMove move) =>
      transaction(() async {
        if (c.heldId != null) return moveHeld(move);
        await openHeld(
          HeldAccount(
            id: move.heldId,
            kind: HeldKind.deposit,
            name: c.name,
            customerId: c.customerId,
            createdAt: move.at,
          ),
          first: move,
        );
        await (update(cakes)..where(
          (r) => r.id.equals(c.id),
        )).write(CakesCompanion(heldId: Value(move.heldId)));
      });

  Future<void> cancelCake(String id, DateTime at) => (update(cakes)..where(
    (c) => c.id.equals(id),
  )).write(CakesCompanion(cancelledAt: Value(at)));

  /// Turns what is left of a deposit into a gift voucher. No money moves.
  Future<void> depositToVoucher(String heldId, String code) =>
      (update(heldAccounts)..where((h) => h.id.equals(heldId))).write(
        HeldAccountsCompanion(
          kind: Value(HeldKind.voucher.name),
          code: Value(code),
        ),
      );
}
