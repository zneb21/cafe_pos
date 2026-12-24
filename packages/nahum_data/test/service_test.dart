import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

const _latte = MenuItem(
  id: 'latte',
  name: 'Latte',
  categoryId: 'coffee',
  variants: [Variant(id: 'i16', name: 'Iced 16oz', price: Money.pesos(175))],
);

DateTime _at(int day, [int hour = 14]) => DateTime(2026, 12, day, hour);
DateTime _d(int day) => DateTime(2026, 12, day);

OrderLine _lattes(int n) =>
    OrderLine(item: _latte, variant: _latte.variants.first, quantity: n);

final _ana = Customer(
  id: 'ana',
  name: 'Ana',
  agreedAt: _at(1),
  phone: '0917 000 0000',
  canCharge: true,
);

var _n = 0;
Order _order(
  String id,
  int day,
  List<OrderLine> lines, {
  OrderDiscount? discount,
  bool regular = true,
}) => Order(
  id: id,
  number: ++_n,
  createdAt: _at(day),
  lines: lines,
  discount: discount,
  customerId: regular ? 'ana' : null,
  customerName: regular ? 'Ana' : null,
);

Order _pay(
  Order o, {
  PaymentMethod method = PaymentMethod.cash,
  int day = 11,
}) => o.pay(
  paymentId: 'p${++_n}',
  method: method,
  tendered: o.balance,
  at: _at(day),
);

HeldMove _move(
  String heldId,
  int pesos, {
  int day = 11,
  PaymentMethod method = PaymentMethod.cash,
}) => HeldMove(
  id: 'm${++_n}',
  heldId: heldId,
  at: _at(day),
  amount: Money.pesos(pesos),
  method: method,
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late PosDatabase db;

  setUp(() async {
    db = PosDatabase(NativeDatabase.memory());
    await db.saveCustomer(_ana);
    for (final d in [10, 11, 12]) {
      await db.openDay(_d(d), Money.zero);
    }
  });
  tearDown(() => db.close());

  Future<CustomerCard> card() async => (await db.customerCard('ana'))!;

  group('customers', () {
    test('owed, visits and stamps follow the orders', () async {
      await db.saveOrder(_pay(_order('a', 11, [_lattes(2)])));
      final tab = _order('b', 11, [
        _lattes(1),
      ]).savePayLater(PayLater.account, customerName: 'Ana');
      await db.saveOrder(tab);
      var c = await card();
      expect(c.stamps, 2, reason: 'nothing for the unpaid one');
      expect(c.owed, const Money.pesos(175));
      expect(c.visits, 2);

      await db.saveOrder(_pay(tab, day: 12));
      c = await card();
      expect(c.stamps, 3);
      expect(c.owed, Money.zero);
    });

    test('saving an order again never adds its stamps twice', () async {
      final o = _pay(_order('a', 11, [_lattes(2)]));
      await db.saveOrder(o);
      await db.saveOrder(o);
      expect((await card()).stamps, 2);
    });

    test('a free drink uses the card, a void gives it back', () async {
      await db.changeStamps('ana', 9, reason: 'Paper card', at: _at(10));
      final free = _order('f', 11, [
        _lattes(1),
      ], discount: freeDrink([_lattes(1)], ManualDiscountKind.stampCard));
      await db.saveOrder(free);
      expect((await card()).stamps, 0);

      // Fewer stamps needed from now on does not rewrite that order.
      await db.saveCafeSettings(const CafeSettings(stampsNeeded: 5));
      await db.saveOrder(free);
      expect((await card()).stamps, 0);

      await db.saveOrder(free.voided('Wrong order'));
      expect((await card()).stamps, 9);
    });

    test('a new name reaches the unpaid orders', () async {
      final o = _order('a', 11, [
        _lattes(1),
      ]).savePayLater(PayLater.tab, customerName: 'Ana');
      await db.saveOrder(o);
      await db.saveCustomer(
        Customer(id: 'ana', name: 'Ana Cruz', agreedAt: _at(1)),
      );
      expect((await db.unpaidOrders()).single.customerName, 'Ana Cruz');
    });

    test('removing someone keeps the sale and drops the person', () async {
      final o = _order('a', 11, [
        _lattes(1),
      ]).savePayLater(PayLater.account, customerName: 'Ana');
      await db.saveOrder(o);
      await expectLater(db.forgetCustomer('ana'), throwsStateError);

      await db.saveOrder(_pay(o));
      await db.addCredit(_ana, _move('h', 100));
      await expectLater(db.forgetCustomer('ana'), throwsStateError);
      final credit = (await db.heldAccountList(customerId: 'ana')).single;
      await db.moveHeld(_move(credit.id, -100));

      await db.forgetCustomer('ana');
      expect(await db.customerCards(), isEmpty);
      final kept = (await db.order('a'))!;
      expect(kept.customerId, isNull);
      expect(kept.customerName, 'Former customer');
      expect(kept.total, const Money.pesos(175));
      for (final t in db.allTables) {
        final rows =
            await db.customSelect('SELECT * FROM ${t.actualTableName}').get();
        expect(
          rows.map((r) => '${r.data}').join(),
          isNot(contains('0917')),
          reason: t.actualTableName,
        );
        expect(
          rows.expand((r) => r.data.values),
          isNot(contains('Ana')),
          reason: t.actualTableName,
        );
      }
    });
  });

  group('money held for later', () {
    final voucher = HeldAccount(
      id: 'v',
      kind: HeldKind.voucher,
      name: 'Ben',
      code: 'ACDEFH',
      createdAt: _at(10),
    );

    test('a voucher is held, not a sale, until it is used', () async {
      await db.openHeld(voucher, first: _move('v', 500, day: 10));
      final sold = await db.moneySummary(_d(10));
      expect(sold.sales, Money.zero);
      expect(sold.collected, Money.zero);
      expect(sold.forLater, const Money.pesos(500));
      expect(sold.held, const Money.pesos(500));
      expect(sold.cash.expected, const Money.pesos(500));

      final found = (await db.voucherByCode(' acd-efh '))!;
      final o = _order('a', 11, [_lattes(2)], regular: false);
      await db.saveOrder(_pay(o, method: found.method));
      final used = await db.moneySummary(_d(11));
      expect(used.sales, const Money.pesos(350));
      expect(used.paidFromHeld, const Money.pesos(350));
      expect(used.collected, Money.zero);
      expect(used.held, const Money.pesos(150));
      expect(used.cash.expected, Money.zero);
      expect((await db.moneySummary(_d(10))).held, const Money.pesos(500));
      expect((await db.heldAccount('v'))!.balance, const Money.pesos(150));
    });

    test('more than there is undoes the whole sale', () async {
      await db.openHeld(voucher, first: _move('v', 100, day: 10));
      final o = _pay(
        _order('a', 11, [_lattes(1)], regular: false),
        method: voucher.method,
      );
      await expectLater(db.saveOrder(o), throwsStateError);
      expect(await db.order('a'), isNull);
      await expectLater(db.moveHeld(_move('v', -101)), throwsStateError);
      expect((await db.heldAccount('v'))!.balance, const Money.pesos(100));
    });

    test('a voided order puts the voucher money back', () async {
      await db.openHeld(voucher, first: _move('v', 500, day: 10));
      final o = _pay(
        _order('a', 11, [_lattes(1)], regular: false),
        method: voucher.method,
      );
      await db.saveOrder(o);
      await db.saveOrder(o.voidWithRefunds('Spilled', at: _at(11)));
      expect((await db.heldAccount('v'))!.balance, const Money.pesos(500));
      final s = await db.moneySummary(_d(11));
      expect(s.held, const Money.pesos(500));
      expect(s.cash.expected, Money.zero);
    });

    test('online money for later is checked at closing too', () async {
      await db.openHeld(
        voucher,
        first: _move('v', 500, method: PaymentMethod.gcash),
      );
      final list = await db.uncheckedPayments(_d(11));
      expect(list.single.what, 'Gift voucher for Ben');
      await db.markPaymentVerified(list.single.paymentId);
      expect(await db.uncheckedPayments(_d(11)), isEmpty);
    });
  });

  test('giving up on a debt is a loss in the report', () async {
    final o = _order('a', 10, [
      _lattes(1),
    ]).savePayLater(PayLater.account, customerName: 'Ana');
    await db.saveOrder(o);
    await db.saveOrder(
      o.writeOff(paymentId: 'w', reason: 'Moved away', at: _at(11)),
    );
    expect((await card()).owed, Money.zero);
    final before = await db.report(_d(10), _d(10));
    final r = await db.report(_d(11), _d(11));
    expect(before.writtenOff, Money.zero);
    expect(r.writtenOff, const Money.pesos(175));
    expect(r.profitBeforeCostOfGoods, const Money.pesos(-175));
  });

  group('cakes', () {
    CakeOrder cake() => CakeOrder(
      id: 'c',
      createdAt: _at(10),
      name: 'Ana',
      customerId: 'ana',
      pickupAt: _at(12),
      details: 'Ube, 8 inch',
      price: const Money.pesos(1500),
    );

    test('deposit, pick-up and void', () async {
      await db.saveCake(cake());
      await db.addCakeDeposit(cake(), _move('d', 500, day: 10));
      var open = (await db.openCakes()).single;
      expect(open.toPay, const Money.pesos(1000));
      await db.addCakeDeposit(open, _move('d', 100, day: 11));
      open = (await db.openCakes()).single;
      expect(open.deposit, const Money.pesos(600));

      final deposit = (await db.heldAccount('d'))!;
      final o = _order('o', 12, [open.line()]);
      final sold = _pay(
        o.pay(
          paymentId: 'dep',
          method: deposit.method,
          tendered: deposit.balance,
          at: _at(12),
        ),
        day: 12,
      );
      await db.saveOrder(sold);
      expect(await db.openCakes(), isEmpty);
      expect((await db.pastCakes()).single.orderId, 'o');
      expect(await db.prepQueue(_d(12)), isEmpty, reason: 'already made');

      final s = await db.moneySummary(_d(12));
      expect(s.sales, const Money.pesos(1500));
      expect(s.collected, const Money.pesos(900));
      expect(s.paidFromHeld, const Money.pesos(600));
      expect(s.held, Money.zero);

      await db.saveOrder(sold.voidWithRefunds('Wrong cake', at: _at(12)));
      expect(await db.openCakes(), hasLength(1));
    });

    test('a cancelled cake can leave a voucher', () async {
      await db.saveCake(cake());
      await db.addCakeDeposit(cake(), _move('d', 500, day: 10));
      await db.depositToVoucher('d', 'MNPRTU');
      await db.cancelCake('c', _at(11));
      expect(await db.openCakes(), isEmpty);
      final v = (await db.voucherByCode('MNPRTU'))!;
      expect(v.balance, const Money.pesos(500));
      expect((await db.moneySummary(_d(11))).cash.expected, Money.zero);
    });
  });

  test('the shelf counts sales, voids and loans', () async {
    const book = ShelfItem(
      id: 'b',
      kind: ShelfKind.book,
      name: 'Poems',
      price: Money.pesos(400),
      cost: Money.pesos(250),
      count: 3,
    );
    await db.saveShelfItem(book);
    final item = book.menuItem;
    final o = _pay(
      _order('a', 11, [OrderLine(item: item, variant: item.variants.first)]),
    );
    await db.saveOrder(o);
    await db.lendBook(
      BookLoan(
        id: 'l',
        shelfId: 'b',
        bookName: 'Poems',
        borrower: 'Ben',
        lentAt: _at(11),
        dueOn: _d(20),
      ),
      deposit: _move('ld', 200),
    );
    var now = (await db.shelf()).single;
    expect((now.sold, now.lent, now.left), (1, 1, 1));
    final r = await db.report(_d(11), _d(11));
    expect(r.costOfGoods, const Money.pesos(250));

    expect((await db.booksOut()).single.heldId, 'ld');
    await db.returnBook('l', _at(12));
    await db.saveOrder(o.voidWithRefunds('Mistake', at: _at(12)));
    now = (await db.shelf()).single;
    expect(now.left, 3);
  });

  test('one open shift each, with its breaks', () async {
    final s = Shift(
      id: 's',
      staffId: 'mara',
      start: _at(11, 17),
      breaks: [(start: _at(11, 19), end: null)],
    );
    await db.saveShift(s);
    await db.saveShift(s);
    expect((await db.openShifts()).single.onBreak, isTrue);
    await expectLater(
      db.saveShift(Shift(id: 't', staffId: 'mara', start: _at(11, 18))),
      throwsStateError,
    );
    await db.removeShift('s');
    expect(await db.openShifts(), isEmpty);
    expect(await db.select(db.shiftBreaks).get(), isEmpty);
  });

  test('an app order keeps the app it came through', () async {
    const app = DeliveryApp(name: 'Foodpanda', commission: 3000);
    final o = Order(
      id: 'x',
      number: 9,
      createdAt: _at(11),
      lines: [_lattes(1)],
      type: OrderType.delivery,
      channel: app.name,
    );
    await db.saveOrder(_pay(o, method: app.method));
    expect((await db.order('x'))!.typeLabel, 'Delivery, Foodpanda');
    final s = await db.moneySummary(_d(11));
    expect(s.cash.expected, Money.zero);
    expect(s.byMethod.single.method.name, 'Foodpanda');
    expect(s.byMethod.single.amount, const Money.pesos(175));
  });
}
