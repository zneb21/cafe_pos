import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

/// Every table, column and index of [db], in an order that does not depend
/// on when each was added.
Future<Map<String, Set<String>>> _shape(PosDatabase db) async {
  final things =
      await db
          .customSelect(
            "SELECT type, name FROM sqlite_master WHERE name NOT LIKE 'sqlite_%'",
          )
          .get();
  return {
    for (final t in things)
      '${t.read<String>('type')} ${t.read<String>('name')}': {
        for (final c
            in await db
                .customSelect(
                  t.read<String>('type') == 'table'
                      ? 'PRAGMA table_info("${t.read<String>('name')}")'
                      : 'PRAGMA index_info("${t.read<String>('name')}")',
                )
                .get())
          [
            for (final MapEntry(:key, :value) in c.data.entries)
              // Its place in the table is the one thing that may differ.
              if (key != 'cid') '$key=$value',
          ].join(' '),
      },
  };
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final day = DateTime(2026, 12, 1);

  test('there is a sample of every older version', () {
    // A new version needs one too: tool/fill_old_versions.py says how.
    for (var v = 1; v < PosDatabase.currentSchema; v++) {
      expect(File('test/old_versions/v$v.sqlite').existsSync(), isTrue);
    }
  });

  for (var v = 1; v < PosDatabase.currentSchema; v++) {
    test('version $v opens with nothing lost', () async {
      final folder = await Directory.systemTemp.createTemp('nahum-upgrade');
      final file = await File(
        'test/old_versions/v$v.sqlite',
      ).copy('${folder.path}/cafe.sqlite');
      final db = PosDatabase(NativeDatabase(file));
      final fresh = PosDatabase(NativeDatabase.memory());
      addTearDown(() async {
        await db.close();
        await fresh.close();
        await folder.delete(recursive: true);
      });

      expect(await _shape(db), await _shape(fresh));
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);

      final orders = await db.ordersOn(day);
      final senior = v >= 5;
      expect(orders.map((o) => o.id), ['o1', 'o2', if (senior) 'o3']);
      final first = orders.first;
      expect(first.customerName, 'Guest 1');
      expect(first.lines.single.modifiers.single.name, 'Oat milk');
      expect(first.total, const Money.pesos(430));
      expect(first.payments.single.change, const Money.pesos(70));
      expect(orders[1].refunds.single.reason, 'Spilled');
      if (senior) {
        expect(orders[2].total, const Money.pesos(80));
        expect(orders[2].bill.vatAmount, Money.zero);
      }

      final r = await db.report(day, day);
      expect(r.orderCount, senior ? 3 : 2);
      expect(r.sales, Money.pesos(senior ? 685 : 605));
      expect(r.refunded, const Money.pesos(50));
      final money = await db.moneySummary(day);
      expect(money.cash.expected, const Money.pesos(1430));
      expect((await db.day(day))!.closedAt, isNotNull);
      if (v >= 4) expect((await db.staff()).single.name, 'Ana');
      if (v >= 10) expect((await db.cafeSettings()).name, 'Old Café');

      // And it goes on working.
      final again = Order(
        id: 'new',
        number: await db.nextOrderNumber(DateTime(2026, 12, 2, 10)),
        createdAt: DateTime(2026, 12, 2, 10),
        lines: first.lines,
      );
      await db.saveOrder(
        again.pay(
          paymentId: 'pnew',
          method: PaymentMethod.cash,
          tendered: again.total,
          at: DateTime(2026, 12, 2, 10),
        ),
      );
      expect((await db.order('new'))!.total, const Money.pesos(430));
    });
  }
}
