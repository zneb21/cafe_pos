import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_pos/data/providers.dart';
import 'package:nahum_pos/features/register/cart.dart';
import 'package:nahum_pos/features/register/checkout.dart';
import 'package:nahum_pos/features/register/payment.dart';
import 'package:nahum_pos/features/staff/staff_providers.dart';

import 'support.dart';

const _latteIced = Variant(
  id: 'i16',
  name: 'Iced 16oz',
  price: Money.pesos(175),
);
const _latte = MenuItem(
  id: 'nahum-latte',
  name: 'Nahum Latte',
  categoryId: 'house-blends',
  variants: [_latteIced],
);
const _pastaV = Variant(id: 'one', name: 'Regular', price: Money.pesos(220));
const _pasta = MenuItem(
  id: 'italian-carbonara',
  name: 'Italian Carbonara',
  categoryId: 'pasta',
  station: Station.kitchen,
  variants: [_pastaV],
);
const _oat = Modifier(id: 'oat-milk', name: 'Oat milk', price: Money.pesos(50));

/// Phase 1 is done when 100 sales survive the app being closed and
/// reopened, and expected cash, per-method totals and unpaid balances
/// match the payments exactly.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('100 sales survive a restart and every total matches', () async {
    final dir = await Directory.systemTemp.createTemp('nahum_phase1_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/cafe_nahum.sqlite');
    final day = DateTime(2026, 12, 11);
    var now = DateTime(2026, 12, 11, 10);
    const owner = StaffMember(id: 'owner', name: 'Mara', role: StaffRole.owner);

    ProviderContainer open(PosDatabase db) => ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        photoStoreProvider.overrideWithValue(MemoryPhotoStore()),
        clockProvider.overrideWithValue(() => now),
        initialStaffProvider.overrideWithValue(owner),
      ],
    );

    // What the sales should add up to, tracked separately from the app.
    const float = Money.pesos(2000);
    var cashKept = Money.zero;
    final byMethod = <String, Money>{};
    final counts = <String, int>{};
    var sales = Money.zero;
    final unpaid = <String, Money>{}; // order id → balance
    void received(PaymentMethod m, Money amount) {
      byMethod[m.id] = (byMethod[m.id] ?? Money.zero) + amount;
      counts[m.id] = (counts[m.id] ?? 0) + 1;
      if (m.kind == PaymentKind.cash) cashKept += amount;
    }

    final random = Random(7);
    final methods = PaymentMethod.defaults;
    final orderIds = <String>[];

    Future<void> sellBatch(ProviderContainer c, int from, int to) async {
      final checkout = c.read(checkoutProvider);
      for (var i = from; i < to; i++) {
        // Ten past ten in the morning to past 1 AM: one business day.
        now = DateTime(2026, 12, 11, 10).add(Duration(minutes: i * 9 + 1));
        final lines = [
          OrderLine(
            item: _latte,
            variant: _latteIced,
            modifiers: [if (i.isEven) _oat],
            quantity: 1 + random.nextInt(3),
          ),
          if (i % 3 == 0) OrderLine(item: _pasta, variant: _pastaV),
        ];
        final total = Money.sum(lines.map((l) => l.total));
        sales += total;

        if (i % 10 == 9) {
          // Saved to pay later; every other one gets part paid in cash.
          final order = await checkout.saveForLater(
            CartState(lines: lines),
            'Guest $i',
          );
          orderIds.add(order.id);
          unpaid[order.id] = total;
          if (i % 20 == 19) {
            const part = Money.pesos(100);
            await checkout.settle(
              order,
              const PaymentResult(method: PaymentMethod.cash, received: part),
            );
            received(PaymentMethod.cash, part);
            unpaid[order.id] = total - part;
          }
          continue;
        }

        final method = methods[i % methods.length];
        final isCash = method.kind == PaymentKind.cash;
        final tendered = isCash
            ? Money(((total.centavos + 49999) ~/ 50000) * 50000) // ₱500s
            : total;
        final sale = await checkout.sell(
          CartState(lines: lines),
          PaymentResult(
            method: method,
            received: tendered,
            reference: isCash || i % 4 == 0 ? null : 'REF$i',
            photo: i % 10 == 1 ? Uint8List.fromList([i]) : null,
          ),
        );
        orderIds.add(sale.order.id);
        expect(sale.payment!.change, tendered - total);
        received(method, total);
      }
    }

    // First half of the day, then the app is closed without warning.
    var db = PosDatabase(NativeDatabase(file));
    var c = open(db);
    await db.openDay(day, float, at: now);
    await sellBatch(c, 0, 50);
    c.dispose();
    await db.close();

    // Reopened: the numbering carries on and the rest of the day sells.
    db = PosDatabase(NativeDatabase(file));
    c = open(db);
    expect(await db.nextOrderNumber(now), 51);
    await sellBatch(c, 50, 100);
    await db.addCashMovement(
      CashMovement(
        kind: CashMovementKind.payOut,
        amount: const Money.pesos(150),
        at: now,
        reason: 'Ice',
      ),
    );
    c.dispose();
    await db.close();

    // Closed again, and reopened to read the totals.
    db = PosDatabase(NativeDatabase(file));
    addTearDown(db.close);

    final orders = await db.ordersOn(day);
    expect(orders, hasLength(100));
    expect(orders.map((o) => o.number), List.generate(100, (i) => i + 1));
    expect(orders.map((o) => o.id).toSet(), orderIds.toSet());
    expect(orders.every((o) => o.staffId == 'owner'), isTrue);
    // Sales after midnight still belong to the 11th.
    expect(orders.last.createdAt.day, 12);

    final summary = await db.moneySummary(day);
    expect(summary.sales, sales);
    expect(summary.cash.float, float);
    expect(summary.cash.expected, float + cashKept - const Money.pesos(150));
    for (final m in summary.byMethod) {
      expect(m.amount, byMethod[m.method.id], reason: m.method.name);
      expect(m.count, counts[m.method.id], reason: m.method.name);
    }
    expect(
      summary.byMethod.map((m) => m.method.id).toSet(),
      byMethod.keys.toSet(),
    );
    expect(summary.collected, Money.sum(byMethod.values));
    expect(summary.collected + summary.newUnpaid, summary.sales);

    final stillOwed = Money.sum(unpaid.values);
    expect(summary.newUnpaid, stillOwed);
    expect(summary.outstanding, stillOwed);
    final unpaidOrders = await db.unpaidOrders();
    expect(unpaidOrders, hasLength(unpaid.length));
    for (final o in unpaidOrders) {
      expect(o.balance, unpaid[o.id]);
    }

    // Every online payment is waiting to be checked; photos are attached.
    final online = summary.byMethod
        .where((m) => m.method.kind.hasReference)
        .fold(0, (n, m) => n + m.count);
    expect(summary.uncheckedReferences, online);
    // Every tenth sale, a GCash one, had a receipt photo taken.
    expect(await db.paymentPhotoEntries(day: day), hasLength(10));
  });
}
