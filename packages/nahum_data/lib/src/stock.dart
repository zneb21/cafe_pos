part of 'database.dart';

/// Amounts and what they were worth, by ingredient id.
typedef _Used = Map<String, ({int amount, int value})>;

String? _encodeUsed(_Used used) =>
    used.isEmpty
        ? null
        : jsonEncode({
          for (final e in used.entries) e.key: [e.value.amount, e.value.value],
        });

_Used _decodeUsed(String? json) =>
    json == null
        ? {}
        : {
          for (final e in (jsonDecode(json) as Map<String, Object?>).entries)
            e.key: (
              amount: (e.value! as List)[0] as int,
              value: (e.value! as List)[1] as int,
            ),
        };

/// How a line is made, leaving out its note.
String _made(String item, String variant, Iterable<String> modifiers) =>
    [item, variant, ...modifiers.toList()..sort()].join('|');

/// What some units of one drink used, taken from as an order is changed.
class _Pool {
  int quantity = 0;
  final _Used used = {};
  int? cost = 0;

  void add(int n, _Used more, int? moreCost) {
    quantity += n;
    for (final MapEntry(:key, :value) in more.entries) {
      final was = used[key];
      used[key] = (
        amount: (was?.amount ?? 0) + value.amount,
        value: (was?.value ?? 0) + value.value,
      );
    }
    cost = cost == null || moreCost == null ? null : cost! + moreCost;
  }

  /// Takes out [n] units and their share. The last units take whatever is
  /// left, so shares always add back up.
  _Pool take(int n) {
    final share = _Pool()..quantity = n;
    for (final MapEntry(:key, :value) in used.entries.toList()) {
      final part = (
        amount: value.amount * n ~/ quantity,
        value: value.value * n ~/ quantity,
      );
      share.used[key] = part;
      used[key] = (
        amount: value.amount - part.amount,
        value: value.value - part.value,
      );
    }
    final c = cost;
    share.cost = c == null ? null : c * n ~/ quantity;
    if (c != null) cost = c - share.cost!;
    quantity -= n;
    return share;
  }
}

/// Ingredients, recipes and everything that moves stock.
extension StockRecords on PosDatabase {
  Future<List<Supplier>> supplierList() async => [
    for (final r
        in await (select(suppliers)
          ..orderBy([(s) => OrderingTerm(expression: s.name.lower())])).get())
      Supplier(id: r.id, name: r.name, contact: r.contact),
  ];

  Future<void> saveSupplier(Supplier s) =>
      into(suppliers).insertOnConflictUpdate(
        SuppliersCompanion.insert(
          id: s.id,
          name: s.name.trim(),
          contact: Value(s.contact.trim()),
        ),
      );

  /// Past deliveries keep the name; ingredients are left without one.
  Future<void> removeSupplier(String id) => transaction(() async {
    await (update(ingredients)..where(
      (i) => i.supplierId.equals(id),
    )).write(const IngredientsCompanion(supplierId: Value(null)));
    await (delete(suppliers)..where((s) => s.id.equals(id))).go();
  });

  /// Everything needed to work out what an order uses and costs.
  Future<RecipeBook> recipeBook() async {
    final rows =
        await (select(ingredients)
              ..where((i) => i.active.equals(true))
              ..orderBy([(i) => OrderingTerm(expression: i.name.lower())]))
            .get();
    final recipes = <RecipeKey, List<RecipePart>>{};
    final batches = <String, List<RecipePart>>{};
    for (final l in await select(recipeLines).get()) {
      final parts =
          l.itemId.isEmpty
              ? batches.putIfAbsent(l.variantId, () => [])
              : recipes.putIfAbsent((
                itemId: l.itemId,
                variantId: l.variantId,
              ), () => []);
      parts.add(RecipePart(l.ingredientId, l.amount));
    }
    final addOns = <String, List<AddOnPart>>{};
    for (final p
        in await (select(addOnParts)
          ..orderBy([(p) => OrderingTerm(expression: p.position)])).get()) {
      addOns
          .putIfAbsent(p.modifierId, () => [])
          .add(
            p.replaces == null
                ? AddsPart(p.ingredientId, p.amount!)
                : SwapsPart(
                  from: p.replaces!,
                  to: p.ingredientId,
                  percent: p.percent!,
                ),
          );
    }
    return RecipeBook(
      recipes: recipes,
      addOns: addOns,
      ingredients: {
        for (final r in rows)
          r.id: Ingredient(
            id: r.id,
            name: r.name,
            unit: StockUnit.values.byName(r.unit),
            packName: r.packName,
            packSize: r.packSize,
            supplierId: r.supplierId,
            lowAt: r.lowAt,
            target: r.target,
            autoSoldOut: r.autoSoldOut,
            onHand: r.onHand,
            cost: r.cost == null ? null : Money(r.cost!),
            batch:
                r.batchMakes == null
                    ? null
                    : BatchRecipe(
                      makes: r.batchMakes!,
                      parts: batches[r.id] ?? const [],
                    ),
          ),
      },
    );
  }

  /// Adds or changes an ingredient. Stock only changes through movements,
  /// so [Ingredient.onHand] counts only for a new one, as its opening
  /// stock.
  Future<void> saveIngredient(
    Ingredient i, {
    required DateTime at,
    String? staffId,
  }) => transaction(() async {
    final parts = i.batch?.parts ?? const <RecipePart>[];
    if (parts.any((p) => p.ingredientId == i.id)) {
      throw ArgumentError('${i.name} cannot be made from itself');
    }
    final row = IngredientsCompanion(
      id: Value(i.id),
      name: Value(i.name.trim()),
      unit: Value(i.unit.name),
      packName: Value(i.packName.trim()),
      packSize: Value(i.packSize),
      supplierId: Value(i.supplierId),
      lowAt: Value(i.lowAt),
      target: Value(i.target),
      autoSoldOut: Value(i.autoSoldOut),
      cost: Value(i.cost?.centavos),
      batchMakes: Value(i.batch?.makes),
      active: const Value(true),
    );
    final changed = await (update(ingredients)
      ..where((r) => r.id.equals(i.id))).write(row);
    if (changed == 0) {
      await into(ingredients).insert(row);
      if (i.onHand != 0) {
        await _move(
          StockMovementKind.opening,
          i.id,
          i.onHand,
          i.costOf(i.onHand)?.centavos ?? 0,
          at: at,
          staffId: staffId,
        );
      }
    }
    await _writeRecipe('', i.id, parts);
  });

  /// Hides an ingredient nothing is made with. Its history stays.
  Future<void> removeIngredient(String id) => transaction(() async {
    final recipes =
        await (select(recipeLines)
          ..where((l) => l.ingredientId.equals(id))).get();
    final extras =
        await (select(addOnParts)..where(
          (p) => p.ingredientId.equals(id) | p.replaces.equals(id),
        )).get();
    final uses = recipes.length + extras.length;
    if (uses > 0) {
      throw StateError('Used in $uses recipe${uses == 1 ? '' : 's'}');
    }
    await _writeRecipe('', id, const []);
    await (update(ingredients)..where((i) => i.id.equals(id))).write(
      const IngredientsCompanion(active: Value(false), batchMakes: Value(null)),
    );
  });

  /// Replaces what goes into one size of an item. Empty removes it.
  Future<void> saveRecipe(
    String itemId,
    String variantId,
    List<RecipePart> parts,
  ) {
    if (itemId.isEmpty) throw ArgumentError.value(itemId, 'itemId');
    return transaction(() => _writeRecipe(itemId, variantId, parts));
  }

  Future<void> _writeRecipe(
    String itemId,
    String variantId,
    List<RecipePart> parts,
  ) async {
    await (delete(recipeLines)..where(
      (l) => l.itemId.equals(itemId) & l.variantId.equals(variantId),
    )).go();
    for (final p in parts) {
      if (p.amount <= 0) {
        throw ArgumentError.value(p.amount, 'amount', 'must be above zero');
      }
      await into(recipeLines).insert(
        RecipeLinesCompanion.insert(
          itemId: itemId,
          variantId: variantId,
          ingredientId: p.ingredientId,
          amount: p.amount,
        ),
      );
    }
  }

  /// Replaces what an add-on uses. Empty removes it.
  Future<void> saveAddOn(String modifierId, List<AddOnPart> parts) =>
      transaction(() async {
        await (delete(addOnParts)
          ..where((p) => p.modifierId.equals(modifierId))).go();
        for (final (i, p) in parts.indexed) {
          await into(addOnParts).insert(switch (p) {
            AddsPart() => AddOnPartsCompanion.insert(
              modifierId: modifierId,
              position: i,
              ingredientId: p.ingredientId,
              amount: Value(p.amount),
            ),
            SwapsPart() => AddOnPartsCompanion.insert(
              modifierId: modifierId,
              position: i,
              ingredientId: p.to,
              replaces: Value(p.from),
              percent: Value(p.percent),
            ),
          });
        }
      });

  /// Forgets recipes of items, sizes and add-ons that left [menu].
  Future<void> keepRecipesOf(MenuCatalog menu) => transaction(() async {
    final sizes = {
      for (final i in menu.items)
        for (final v in i.variants) (i.id, v.id),
    };
    final extras = {
      for (final g in menu.modifierGroups.values)
        for (final m in g.modifiers) m.id,
    };
    final saved =
        await (selectOnly(recipeLines, distinct: true)
              ..addColumns([recipeLines.itemId, recipeLines.variantId])
              ..where(recipeLines.itemId.equals('').not()))
            .map(
              (r) => (
                r.read(recipeLines.itemId)!,
                r.read(recipeLines.variantId)!,
              ),
            )
            .get();
    for (final (item, variant) in saved) {
      if (!sizes.contains((item, variant))) {
        await _writeRecipe(item, variant, const []);
      }
    }
    await (delete(addOnParts)..where((p) => p.modifierId.isNotIn(extras))).go();
  });

  Future<Ingredient> _ingredient(String id) async {
    final i = (await recipeBook()).ingredients[id];
    if (i == null) throw ArgumentError('Unknown ingredient "$id"');
    return i;
  }

  /// Puts a delivery on the shelf at what was paid for it, and records
  /// the expense in the same step.
  Future<void> receiveDelivery({
    required String id,
    required DateTime at,
    required List<DeliveryLine> lines,
    required Expense? expense,
    String? supplierName,
    String? staffId,
  }) => transaction(() async {
    if (lines.isEmpty) throw ArgumentError('Nothing was delivered');
    if (expense != null) await addExpense(expense);
    await into(deliveries).insert(
      DeliveriesCompanion.insert(
        id: id,
        at: at,
        supplierName: Value(supplierName),
        total: Money.sum(lines.map((l) => l.paid)).centavos,
        expenseId: Value(expense?.id),
        staffId: Value(staffId),
      ),
    );
    for (final l in lines) {
      final i = await _ingredient(l.ingredientId);
      await _setCost(i.id, i.costAfter(l.amount, l.paid));
      await _move(
        StockMovementKind.delivery,
        i.id,
        l.amount,
        l.paid.centavos,
        at: at,
        staffId: staffId,
        deliveryId: id,
      );
    }
  });

  /// Records [amount] thrown away, and returns what it was worth.
  Future<Money> wasteStock(
    String ingredientId,
    int amount, {
    required DateTime at,
    required String reason,
    String? staffId,
  }) => transaction(() async {
    if (amount <= 0) throw ArgumentError.value(amount, 'amount');
    if (reason.trim().isEmpty) throw ArgumentError('Say why');
    final i = await _ingredient(ingredientId);
    final worth = i.costOf(amount) ?? Money.zero;
    await _move(
      StockMovementKind.waste,
      i.id,
      -amount,
      -worth.centavos,
      at: at,
      reason: reason.trim(),
      staffId: staffId,
    );
    return worth;
  });

  /// Sets stock to what was [counted], and returns how far each was off.
  Future<Map<String, int>> countStock(
    Map<String, int> counted, {
    required DateTime at,
    String? staffId,
  }) => transaction(() async {
    final book = await recipeBook();
    final off = <String, int>{};
    for (final MapEntry(key: id, value: amount) in counted.entries) {
      final i = book.ingredients[id];
      if (i == null) throw ArgumentError('Unknown ingredient "$id"');
      if (amount < 0) throw ArgumentError.value(amount, i.name);
      final by = amount - i.onHand;
      if (by != 0) {
        off[id] = by;
        await _move(
          StockMovementKind.count,
          id,
          by,
          i.costOf(by)?.centavos ?? 0,
          at: at,
          staffId: staffId,
        );
      }
      await (update(ingredients)..where(
        (r) => r.id.equals(id),
      )).write(IngredientsCompanion(countedAt: Value(at)));
    }
    return off;
  });

  /// Makes [amount] of something prepared here from what goes into it.
  Future<void> makeBatch(
    String ingredientId,
    int amount, {
    required DateTime at,
    String? staffId,
  }) => transaction(() async {
    if (amount <= 0) throw ArgumentError.value(amount, 'amount');
    final book = await recipeBook();
    final made = book.ingredients[ingredientId];
    final batch = made?.batch;
    if (made == null || batch == null || batch.parts.isEmpty) {
      throw StateError('Say what goes into it first');
    }
    final used = {
      for (final p in batch.parts)
        p.ingredientId: (p.amount * amount / batch.makes).round(),
    };
    final cost = book.costOf(used);
    for (final MapEntry(key: id, value: n) in used.entries) {
      await _move(
        StockMovementKind.batchUsed,
        id,
        -n,
        -(book.ingredients[id]?.costOf(n)?.centavos ?? 0),
        at: at,
        staffId: staffId,
      );
    }
    if (cost != null) await _setCost(made.id, made.costAfter(amount, cost));
    await _move(
      StockMovementKind.batchMade,
      made.id,
      amount,
      cost?.centavos ?? 0,
      at: at,
      staffId: staffId,
    );
  });

  Future<void> _setCost(String id, Money cost) => (update(ingredients)..where(
    (i) => i.id.equals(id),
  )).write(IngredientsCompanion(cost: Value(cost.centavos)));

  /// Writes a movement and keeps the stock on hand in step with it.
  /// [soldOn] adds it to that business day's sales instead of a new row.
  Future<void> _move(
    StockMovementKind kind,
    String ingredientId,
    int amount,
    int value, {
    required DateTime at,
    String? reason,
    String? staffId,
    String? deliveryId,
    String? orderId,
  }) async {
    final date = PosDatabase.dateKey(businessDay.dateOf(at));
    await (update(ingredients)..where((i) => i.id.equals(ingredientId))).write(
      IngredientsCompanion.custom(
        onHand: ingredients.onHand + Variable(amount),
      ),
    );
    if (kind == StockMovementKind.sale) {
      final merged = await (update(stockMovements)..where(
        (m) =>
            m.businessDate.equals(date) &
            m.kind.equals(kind.name) &
            m.ingredientId.equals(ingredientId),
      )).write(
        StockMovementsCompanion.custom(
          amount: stockMovements.amount + Variable(amount),
          value: stockMovements.value + Variable(value),
        ),
      );
      if (merged > 0) return;
    }
    await into(stockMovements).insert(
      StockMovementsCompanion.insert(
        at: at,
        businessDate: date,
        ingredientId: ingredientId,
        kind: kind.name,
        amount: amount,
        value: value,
        reason: Value(reason),
        staffId: Value(staffId),
        deliveryId: Value(deliveryId),
        orderId: Value(orderId),
      ),
    );
  }

  /// Moves stock for [order] as it is saved, and returns what each line
  /// used and cost, to keep with it. Units already on the saved order keep
  /// what they used and cost at the time; only new ones use stock now, and
  /// units taken off give it back. Runs inside [saveOrder]'s transaction.
  Future<List<({String? used, int? cost})>> _stockFor(
    Order order, {
    required bool wasMade,
    required DateTime? at,
  }) async {
    final before =
        await (select(orders)
          ..where((o) => o.id.equals(order.id))).getSingleOrNull();
    final pools = <String, _Pool>{};
    if (before != null) {
      final rows =
          await (select(orderLines)
            ..where((l) => l.orderId.equals(order.id))).get();
      final extras = <int, List<String>>{};
      for (final m
          in await (select(lineModifiers)
            ..where((m) => m.lineId.isIn(rows.map((l) => l.id)))).get()) {
        extras.putIfAbsent(m.lineId, () => []).add(m.modifierId);
      }
      for (final l in rows) {
        pools
            .putIfAbsent(
              _made(l.itemId, l.variantId, extras[l.id] ?? const []),
              _Pool.new,
            )
            .add(l.quantity, _decodeUsed(l.used), l.cost);
      }
    }

    final when = at ?? order.createdAt;
    // What each kept unit used. An order made and voided before it was
    // ever saved used nothing.
    RecipeBook? book;
    final fresh = <String, ({int amount, int value})>{};
    final result = <({String? used, int? cost})>[];
    for (final line in order.lines) {
      final pool =
          pools[_made(
            line.item.id,
            line.variant.id,
            line.modifiers.map((m) => m.id),
          )];
      final kept = pool == null ? 0 : min(pool.quantity, line.quantity);
      final share = kept == 0 ? _Pool() : pool!.take(kept);
      final more = line.quantity - kept;
      if (more > 0 && !order.isVoided) {
        book ??= await recipeBook();
        final extra = line.copyWith(quantity: more);
        final used = {
          for (final e in book.usage(extra).entries)
            e.key: (
              amount: e.value,
              value: book.ingredients[e.key]?.costOf(e.value)?.centavos ?? 0,
            ),
        };
        for (final MapEntry(:key, :value) in used.entries) {
          final was = fresh[key];
          fresh[key] = (
            amount: (was?.amount ?? 0) + value.amount,
            value: (was?.value ?? 0) + value.value,
          );
        }
        final cost =
            line.item.categoryId == ShelfItem.categoryId
                ? await _shelfCost(line.variant.id, more)
                : book.costOfLine(extra)?.centavos;
        share.add(more, used, cost);
      } else if (more > 0) {
        share.cost = null;
      }
      result.add((used: _encodeUsed(share.used), cost: share.cost));
    }
    for (final MapEntry(:key, :value) in fresh.entries) {
      await _move(
        StockMovementKind.sale,
        key,
        -value.amount,
        -value.value,
        at: order.createdAt,
      );
    }

    // Taken off the order, or all of it when the order is voided now.
    final voidedNow = order.isVoided && before?.voidReason == null;
    final back = _Pool();
    for (final p in pools.values) {
      if (p.quantity > 0) back.add(p.quantity, p.used, p.cost);
    }
    if (voidedNow) {
      for (final r in result) {
        back.add(0, _decodeUsed(r.used), r.cost);
      }
    }
    for (final MapEntry(:key, :value) in back.used.entries) {
      if (value.amount == 0 && value.value == 0) continue;
      await _move(
        StockMovementKind.returned,
        key,
        value.amount,
        value.value,
        at: when,
        reason: order.voidReason,
        orderId: order.id,
      );
      // Made and then voided: it left the shelf all the same.
      if (voidedNow && wasMade) {
        await _move(
          StockMovementKind.waste,
          key,
          -value.amount,
          -value.value,
          at: when,
          reason: 'Order #${order.number} voided: ${order.voidReason}',
          orderId: order.id,
        );
      }
    }
    return result;
  }

  /// The latest changes to one ingredient, newest first.
  Future<List<StockMovement>> stockHistory(
    String ingredientId, {
    int limit = 60,
  }) async => [
    for (final r
        in await (select(stockMovements)
              ..where((m) => m.ingredientId.equals(ingredientId))
              ..orderBy([
                (m) => OrderingTerm.desc(m.businessDate),
                (m) => OrderingTerm.desc(m.id),
              ])
              ..limit(limit))
            .get())
      StockMovement(
        at: r.at,
        ingredientId: r.ingredientId,
        kind: StockMovementKind.values.byName(r.kind),
        amount: r.amount,
        value: Money(r.value),
        reason: r.reason,
        staffId: r.staffId,
      ),
  ];

  /// What was paid for an ingredient, newest first.
  Future<List<PricePoint>> priceHistory(
    String ingredientId, {
    int limit = 20,
  }) async {
    final rows =
        await (select(stockMovements).join([
                leftOuterJoin(
                  deliveries,
                  deliveries.id.equalsExp(stockMovements.deliveryId),
                ),
              ])
              ..where(
                stockMovements.ingredientId.equals(ingredientId) &
                    stockMovements.kind.equals(StockMovementKind.delivery.name),
              )
              ..orderBy([
                OrderingTerm.desc(stockMovements.businessDate),
                OrderingTerm.desc(stockMovements.id),
              ])
              ..limit(limit))
            .get();
    return [
      for (final r in rows)
        PricePoint(
          at: r.readTable(stockMovements).at,
          amount: r.readTable(stockMovements).amount,
          paid: Money(r.readTable(stockMovements).value),
          supplier: r.readTableOrNull(deliveries)?.supplierName,
        ),
    ];
  }

  /// Where every ingredient went over business days [from] to [to].
  Future<Map<String, IngredientUse>> stockUse(
    DateTime from,
    DateTime to,
  ) async {
    final rows =
        await customSelect(
          'SELECT ingredient_id AS ingredient, '
          'CASE WHEN business_date < ?1 THEN NULL ELSE kind END AS what, '
          'SUM(amount) AS amount, SUM(value) AS value FROM stock_movements '
          'WHERE business_date <= ?2 GROUP BY ingredient, what',
          variables: [
            Variable(PosDatabase.dateKey(from)),
            Variable(PosDatabase.dateKey(to)),
          ],
        ).get();
    final uses = <String, IngredientUse>{};
    for (final r in rows) {
      final id = r.read<String>('ingredient');
      final use = uses.putIfAbsent(id, () => IngredientUse(id));
      final amount = r.read<int>('amount');
      if (r.read<String?>('what') case final what?) {
        final kind = StockMovementKind.values.byName(what);
        use.moved[kind] = amount;
        use.value[kind] = Money(r.read<int>('value'));
      } else {
        use.opening = amount;
      }
    }
    return uses;
  }
}
