import 'dart:convert';

import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_pos/features/register/menu_provider.dart';

/// Four weeks of sales up to yesterday, with a refund, a void and an expense.
Future<void> fillHistory(PosDatabase db) async {
  final items = MenuCatalog.fromJson(
    jsonDecode(await bundledMenuJson()) as Map<String, Object?>,
  ).items.take(4).toList();
  var n = 0;
  for (var back = 28; back >= 1; back--) {
    final date = DateTime(2026, 12, 11 - back);
    await db.openDay(date, const Money.pesos(1000));
    for (var k = 0; k < 9; k++) {
      n++;
      final at = DateTime(2026, 12, 11 - back, 15 + k);
      // The last two weeks sell more of the first item.
      var o = Order(
        id: 'h$n',
        number: k + 1,
        createdAt: at,
        staffId: 'owner',
        lines: [
          OrderLine(
            item: items[k % 4],
            variant: items[k % 4].variants.first,
            quantity: back <= 14 && k % 4 == 0 ? 3 : 1,
          ),
        ],
      );
      o = o.pay(
        paymentId: 'hp$n',
        method: k.isEven ? PaymentMethod.cash : PaymentMethod.gcash,
        tendered: o.total,
        at: at,
      );
      if (n == 100) o = o.voidWithRefunds('Wrong order', at: at);
      if (n == 150) {
        o = o.refund(
          method: o.payments.first.method,
          amount: const Money.pesos(20),
          at: at,
          reason: 'Spilled',
        );
      }
      await db.saveOrder(o);
    }
    final due = (await db.moneySummary(date)).cash.expected;
    await db.closeDay(
      date,
      counted: back == 3 ? due - const Money.pesos(50) : due,
      note: back == 3 ? 'Long queue' : null,
    );
  }
  await db.addExpense(
    Expense(
      id: 'e1',
      at: DateTime(2026, 12, 9, 16),
      category: ExpenseCategory.values.first,
      description: 'Ice',
      amount: const Money.pesos(120),
      fromDrawer: false,
    ),
  );
}
