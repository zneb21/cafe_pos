@Timeout(Duration(minutes: 5))
library;

import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show Batch, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

const _orders = 50000;
final _firstDay = DateTime(2026, 1, 1);
final _lastDay = DateTime(2026, 12, 31);

/// Shared build machines are slower than a till, so the limits are looser
/// there; on a normal computer they are the plan's own.
final _slack = Platform.environment['CI'] == null ? 1 : 4;

/// Fills [db] with a busy year: 137 orders a day, one in ten a tab, one in
/// twelve with a senior.
Future<void> fillYear(PosDatabase db) async {
  final r = Random(7);
  String key(DateTime d) => PosDatabase.dateKey(d);
  var line = 0;
  for (var from = 0; from < _orders; from += 5000) {
    await db.batch((Batch b) {
      for (var i = from; i < from + 5000; i++) {
        final day = _firstDay.add(Duration(days: i * 365 ~/ _orders));
        final at = DateTime(
          day.year,
          day.month,
          day.day,
          9,
        ).add(Duration(minutes: r.nextInt(16 * 60)));
        final id = 'o$i';
        final tab = i % 10 == 0;
        final senior = i % 12 == 0;
        b.insert(
          db.orders,
          OrdersCompanion.insert(
            id: id,
            number: i % 137 + 1,
            businessDate: key(day),
            createdAt: at,
            payLater: Value(tab ? 'tab' : null),
            customerName: Value(tab ? 'Ana' : null),
            prepStage: const Value('done'),
            staffId: const Value('mara'),
          ),
        );
        var gross = 0;
        for (var l = 0; l < 1 + i % 3; l++) {
          line++;
          final price = 12000 + 500 * r.nextInt(20);
          gross += price + (l == 0 ? 3000 : 0);
          b.insert(
            db.orderLines,
            OrderLinesCompanion.insert(
              id: Value(line),
              orderId: id,
              position: l,
              itemId: 'item${r.nextInt(80)}',
              itemName: 'Item',
              categoryId: 'coffee',
              station: 'bar',
              variantId: 'v',
              variantName: 'Iced',
              variantPrice: price,
              quantity: 1,
              // Four in five items have a known cost.
              cost: Value(line % 5 == 0 ? null : 4000),
            ),
          );
          if (l == 0) {
            b.insert(
              db.lineModifiers,
              LineModifiersCompanion.insert(
                lineId: line,
                position: 0,
                modifierId: 'oat',
                name: 'Oat',
                price: 3000,
              ),
            );
          }
        }
        if (senior) {
          b
            ..insert(
              db.orderDiscounts,
              OrderDiscountsCompanion.insert(
                orderId: id,
                kind: 'statutory',
                diners: const Value(1),
                ruleVersion: const Value(2),
              ),
            )
            ..insert(
              db.discountHolders,
              DiscountHoldersCompanion.insert(
                orderId: id,
                position: 0,
                type: 'seniorCitizen',
                idNumber: '$i',
                name: 'Lola',
              ),
            );
        }
        // One tab in fifty is still owed.
        if (i % 500 == 0) continue;
        b.insert(
          db.payments,
          PaymentsCompanion.insert(
            id: 'p$i',
            orderId: id,
            methodId: 'cash',
            methodName: 'Cash',
            methodKind: 'cash',
            amount: senior ? (gross / 1.12 * 0.8).round() : gross,
            tendered: gross,
            at: at,
          ),
        );
      }
    });
  }
}

/// 40 ingredients that moved every day of the year, and a recipe of six for
/// every item.
Future<void> _fillStock(PosDatabase db) async {
  for (var i = 0; i < 40; i++) {
    await db.saveIngredient(
      Ingredient(
        id: 'g$i',
        name: 'Ingredient $i',
        unit: StockUnit.gram,
        onHand: 1000000000,
        cost: const Money.pesos(300),
      ),
      at: _firstDay,
    );
  }
  for (var i = 0; i < 80; i++) {
    await db.saveRecipe('item$i', 'v', [
      for (var p = 0; p < 6; p++) RecipePart('g${(i + p) % 40}', 10000),
    ]);
  }
  await db.saveAddOn('oat', const [AddsPart('g0', 30000)]);
  await db.batch((Batch b) {
    for (var d = 0; d < 365; d++) {
      final at = _firstDay.add(Duration(days: d, hours: 12));
      for (var i = 0; i < 40; i++) {
        b.insert(
          db.stockMovements,
          StockMovementsCompanion.insert(
            ingredientId: 'g$i',
            businessDate: PosDatabase.dateKey(at),
            at: at,
            kind: StockMovementKind.sale.name,
            amount: -200000,
            value: 6000,
          ),
        );
      }
    }
  });
}

/// The database's sums must match the careful calculation exactly.
void _same(SalesReport a, SalesReport b) {
  expect(a.orderCount, b.orderCount);
  expect(a.sales, b.sales);
  expect(a.grossSales, b.grossSales);
  expect(a.vatAmount, b.vatAmount);
  expect(a.unpaid, b.unpaid);
  expect(a.byDay, b.byDay);
  expect(a.byHour, b.byHour);
  expect(a.byMethod, b.byMethod);
  expect(a.byCategory, b.byCategory);
  expect(a.byStaff, b.byStaff);
  expect(a.addOns, b.addOns);
  expect(a.barItems, b.barItems);
  expect(a.discounts, b.discounts);
  expect(a.costOfGoods, b.costOfGoods);
  expect(a.salesWithoutCost, b.salesWithoutCost);
  expect(a.statutorySales.length, b.statutorySales.length);
  expect(
    {for (final i in a.items.values) i.itemId: (i.quantity, i.sales)},
    {for (final i in b.items.values) i.itemId: (i.quantity, i.sales)},
  );
}

void main() {
  late Directory dir;
  late PosDatabase db;

  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    dir = await Directory.systemTemp.createTemp('nahum-year');
    db = PosDatabase(NativeDatabase.createInBackground(File('${dir.path}/y')));
    await fillYear(db);
    await db.fillTotals();
    await _fillStock(db);
  });
  tearDownAll(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<T> within<T>(int ms, String what, Future<T> Function() work) async {
    await work(); // The first run also warms up the code.
    final watch = Stopwatch()..start();
    final result = await work();
    // Shown so a slow drift is seen before it fails.
    // ignore: avoid_print
    print('$what: ${watch.elapsedMilliseconds} ms');
    expect(watch.elapsedMilliseconds, lessThan(ms * _slack), reason: what);
    return result;
  }

  test('a year of sales stays quick', () async {
    final busy = DateTime(2026, 12, 30);
    final month = await within(
      1000,
      'month report',
      () => db.report(DateTime(2026, 12), _lastDay),
    );
    expect(month.orderCount, greaterThan(3000));
    final year = await within(
      1000,
      'year report',
      () => db.report(_firstDay, _lastDay),
    );
    expect(year.orderCount, _orders);
    _same(
      month,
      SalesReport.compute(
        start: month.start,
        end: month.end,
        orders: [
          for (var d = 1; d <= 31; d++)
            ...await db.ordersOn(DateTime(2026, 12, d)),
        ],
      ),
    );
    await within(300, 'money screen', () => db.moneySummary(busy));
    final owed = await within(300, 'unpaid orders', db.unpaidOrders);
    expect(owed, hasLength(_orders ~/ 500));
    expect(
      (await db.moneySummary(_lastDay)).outstanding,
      Money.sum(owed.map((o) => o.balance)),
    );
    await within(300, 'orders of a day', () => db.ordersOn(busy));
    await within(300, 'queue', () => db.prepQueue(busy));
    await within(300, 'tables', db.tableStatuses);
    await within(300, 'next number', () => db.nextOrderNumber(busy));

    final sold = (await db.ordersOn(busy)).first;
    await within(300, 'saving a sale again', () => db.saveOrder(sold));
    var n = 0;
    await within(
      300,
      'a new sale that uses stock',
      () => db.saveOrder(
        Order(
          id: 'new${n++}',
          number: 900 + n,
          createdAt: busy.add(const Duration(hours: 12)),
          lines: sold.lines,
        ),
      ),
    );
    expect((await db.order('new0'))!.lines.first.cost, isNotNull);
    await within(300, 'recipe book', db.recipeBook);
    await within(300, 'stock history', () => db.stockHistory('g1'));
    await within(
      1000,
      'a year of stock use',
      () => db.stockUse(_firstDay, _lastDay),
    );
  });
}
