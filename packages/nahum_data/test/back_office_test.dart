import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

const pastaV = Variant(id: 'one', name: 'Regular', price: Money.pesos(220));
const carbonara = MenuItem(
  id: 'italian-carbonara',
  name: 'Italian Carbonara',
  categoryId: 'pasta',
  station: Station.kitchen,
  variants: [pastaV],
);

DateTime t(int day, int hour, [int minute = 0]) =>
    DateTime(2026, 12, day, hour, minute);

Order pasta(String id, int number, DateTime at) => Order(
  id: id,
  number: number,
  createdAt: at,
  lines: [OrderLine(item: carbonara, variant: pastaV)],
);

/// Every row of every table, in a fixed order, to compare two databases.
Future<String> dump(PosDatabase db) async {
  final out = <String, Object?>{};
  for (final table in db.allTables) {
    final name = table.actualTableName;
    final rows = await db.customSelect('SELECT * FROM "$name"').get();
    final list = [
      for (final r in rows)
        {
          for (final MapEntry(:key, :value) in r.data.entries)
            key: value is Uint8List ? base64Encode(value) : value,
        },
    ]..sort((a, b) => jsonEncode(a).compareTo(jsonEncode(b)));
    out[name] = list;
  }
  return jsonEncode(out);
}

/// One of everything the café keeps.
Future<void> fillCafe(PosDatabase db) async {
  await db.addStaff(
    const StaffMember(id: 'joy', name: 'Joy', role: StaffRole.cashier),
    PinHash.create('2468'),
    at: t(11, 7),
  );
  await db.openDay(
    DateTime(2026, 12, 11),
    const Money.pesos(1000),
    at: t(11, 7),
  );
  await db.saveCafeSettings(
    const CafeSettings(tin: '123-456-789-00000', setupDone: true),
  );
  await db.saveMenuJson('{"categories":[],"modifierGroups":[]}', t(11, 7));
  await db.setPaymentQr('gcash', Uint8List.fromList([1, 2, 3]));
  final paid = pasta('a', 1, t(11, 9)).pay(
    paymentId: 'pa',
    method: PaymentMethod.gcash,
    tendered: const Money.pesos(220),
    at: t(11, 9),
    reference: 'REF-1',
  );
  await db.saveOrder(paid);
  await db.addPaymentPhoto('pa', 'pa-1.jpg', at: t(11, 9));
  await db.saveOrder(
    pasta('b', 2, t(11, 10))
        .withDiscount(
          StatutoryDiscount(
            holders: [
              DiscountHolder(
                type: SpecialDiscountType.pwd,
                idNumber: 'PWD-9',
                name: 'Ana',
              ),
            ],
          ),
        )
        .savePayLater(PayLater.tab, customerName: 'Ana'),
  );
  await db.saveOrder(
    pasta('c', 3, t(11, 11))
        .pay(
          paymentId: 'pc',
          method: PaymentMethod.cash,
          tendered: const Money.pesos(500),
          at: t(11, 11),
        )
        .refund(
          method: PaymentMethod.cash,
          amount: const Money.pesos(20),
          at: t(11, 12),
          reason: 'Cold',
        ),
  );
  await db.addCashMovement(
    CashMovement(
      kind: CashMovementKind.payOut,
      amount: const Money.pesos(60),
      at: t(11, 13),
      reason: 'Ice',
    ),
  );
  await db.addExpense(
    Expense(
      id: 'e1',
      at: t(11, 14),
      category: ExpenseCategory.utilities,
      description: 'Water bill',
      amount: const Money.pesos(800),
      fromDrawer: false,
    ),
  );
  await db.saveTable(
    CafeTable(id: 't1', name: 'Study 1', area: TableArea.studyCorner),
  );
  await db.addAudit(
    AuditEntry(
      at: t(11, 15),
      action: AuditAction.discountGiven,
      detail: 'PWD',
      staffId: 'joy',
    ),
  );
  await db.closeDay(
    DateTime(2026, 12, 11),
    counted: const Money.pesos(1640),
    at: t(11, 22),
  );
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late PosDatabase db;

  setUp(() => db = PosDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('settings, the menu and QR codes are kept', () async {
    expect((await db.cafeSettings()).setupDone, isFalse);
    expect(await db.menuJson(), isNull);
    await db.saveCafeSettings(
      const CafeSettings(name: 'Nahum', vatStatus: VatStatus.nonVat),
    );
    await db.saveMenuJson('{"a":1}', t(11, 9));
    await db.saveMenuJson('{"a":2}', t(11, 10));
    await db.setPaymentQr('gcash', Uint8List.fromList([9]));
    await db.setPaymentQr('maya', Uint8List.fromList([8]));
    await db.setPaymentQr('maya', null);

    final s = await db.cafeSettings();
    expect(s.name, 'Nahum');
    expect(s.vatStatus, VatStatus.nonVat);
    expect(await db.menuJson(), '{"a":2}');
    expect((await db.paymentQrCodes()).keys, ['gcash']);
  });

  test('an order keeps the VAT status it was made with', () async {
    await db.saveOrder(
      Order(
        id: 'n',
        number: 1,
        createdAt: t(11, 9),
        lines: [OrderLine(item: carbonara, variant: pastaV)],
        vatStatus: VatStatus.nonVat,
      ),
    );
    expect((await db.order('n'))!.vatStatus, VatStatus.nonVat);
  });

  test('expenses by day, and drawer ones in the day\'s cash', () async {
    await db.openDay(DateTime(2026, 12, 11), const Money.pesos(1000));
    for (final (id, at, drawer) in [
      ('a', t(11, 9), true),
      ('b', t(12, 4), false),
      ('c', t(12, 6), true),
    ]) {
      await db.addExpense(
        Expense(
          id: id,
          at: at,
          category: ExpenseCategory.supplies,
          description: 'Cups $id',
          amount: const Money.pesos(100),
          fromDrawer: drawer,
        ),
      );
    }
    final day = DateTime(2026, 12, 11);
    final list = await db.expensesBetween(
      db.businessDay.startOf(day),
      db.businessDay.endOf(day),
    );
    // 4 AM on the 12th still belongs to the 11th; newest first.
    expect(list.map((e) => e.id), ['b', 'a']);
    expect((await db.moneySummary(day)).cash.payOuts, const Money.pesos(100));
    await db.removeExpense('a');
    expect((await db.moneySummary(day)).cash.payOuts, Money.zero);
  });

  test('reports cover a range of business days', () async {
    await db.saveOrder(pasta('a', 1, t(10, 9)));
    await db.saveOrder(pasta('b', 1, t(11, 9)));
    // Past midnight but before 5 AM: still the 11th.
    await db.saveOrder(pasta('c', 2, t(12, 2)));
    await db.saveOrder(pasta('d', 1, t(12, 9)));

    final one = await db.report(DateTime(2026, 12, 11), DateTime(2026, 12, 11));
    expect(one.orderCount, 2);
    expect(one.byHour.keys.toSet(), {9, 2});
    final three = await db.report(
      DateTime(2026, 12, 10),
      DateTime(2026, 12, 12),
    );
    expect(three.orderCount, 4);
    expect(three.byDay.keys.toList()..sort(), [
      DateTime(2026, 12, 10),
      DateTime(2026, 12, 11),
      DateTime(2026, 12, 12),
    ]);
    expect(three.byDay[DateTime(2026, 12, 11)], const Money.pesos(440));
  });

  test('backup, wipe and restore give identical data', () async {
    await fillCafe(db);
    final before = await dump(db);
    expect(await db.orderCount(), 3);

    final dir = await Directory.systemTemp.createTemp('nahum-test');
    addTearDown(() => dir.delete(recursive: true));
    final file = '${dir.path}${Platform.pathSeparator}backup.db';
    await db.copyTo(file);

    // Wipe: replace everything with an empty database.
    final empty = PosDatabase(NativeDatabase.memory());
    await db.replaceWith(empty);
    await empty.close();
    expect(await db.orderCount(), 0);
    expect(await db.staff(), isEmpty);
    expect(await dump(db), isNot(before));

    final backup = PosDatabase(NativeDatabase(File(file)));
    await db.replaceWith(backup);
    await backup.close();
    expect(await dump(db), before);

    // And the restored data works, not just matches.
    final day = DateTime(2026, 12, 11);
    final money = await db.moneySummary(day);
    expect(money.cash.expected, const Money.pesos(1000 + 220 - 20 - 60));
    expect((await db.unpaidOrders()).single.customerName, 'Ana');
    expect(await db.staffPin('joy'), isNotNull);
    await db.saveOrder(
      pasta('d', await db.nextOrderNumber(t(11, 16)), t(11, 16)),
    );
    expect(await db.orderCount(), 4);
  });
}
