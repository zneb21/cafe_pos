import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

const latteSize = Variant(
  id: 'i16',
  name: 'Iced 16oz',
  price: Money.pesos(175),
);
const latte = MenuItem(
  id: 'latte',
  name: 'Nahum Latte',
  categoryId: 'c',
  variants: [latteSize],
);
const pastaSize = Variant(id: 'one', name: 'Regular', price: Money.pesos(220));
const pasta = MenuItem(
  id: 'carbonara',
  name: 'Italian Carbonara',
  categoryId: 'pasta',
  variants: [pastaSize],
);

DateTime t(int hour, [int minute = 0]) => DateTime(2026, 12, 11, hour, minute);

Order make(
  String id,
  DateTime at,
  MenuItem item,
  Variant v, {
  int qty = 1,
  PayLater? payLater,
  String? name,
  String? customerId,
}) => Order(
  id: id,
  number: 1,
  createdAt: at,
  lines: [OrderLine(item: item, variant: v, quantity: qty)],
  payLater: payLater,
  customerName: name,
  customerId: customerId,
);

void main() {
  const businessDay = BusinessDay();
  final day = DateTime(2026, 12, 11);
  final start = businessDay.startOf(day);
  final end = businessDay.endOf(day);

  // One café day.
  final a = make('a', t(10), latte, latteSize).pay(
    paymentId: 'pa',
    method: PaymentMethod.cash,
    tendered: const Money.pesos(200),
    at: t(10, 1),
  );
  final b = make('b', t(11), pasta, pastaSize).pay(
    paymentId: 'pb',
    method: PaymentMethod.gcash,
    tendered: const Money.pesos(220),
    at: t(11, 1),
    reference: '9001',
  );
  final c = make(
    'c',
    t(12),
    latte,
    latteSize,
    qty: 2,
    payLater: PayLater.tab,
    name: 'Ana',
  ).pay(
    paymentId: 'pc',
    method: PaymentMethod.cash,
    tendered: const Money.pesos(100),
    at: t(13),
  );
  // Ben's account order from last night, settled today by Maya.
  final d = make(
    'd',
    DateTime(2026, 12, 10, 20),
    pasta,
    pastaSize,
    payLater: PayLater.account,
    name: 'Ben',
    customerId: 'c-ben',
  ).pay(
    paymentId: 'pd',
    method: PaymentMethod.maya,
    tendered: const Money.pesos(220),
    at: t(14),
    reference: '7788',
  );
  final dVerified = Order(
    id: d.id,
    number: d.number,
    createdAt: d.createdAt,
    lines: d.lines,
    payLater: d.payLater,
    customerName: d.customerName,
    customerId: d.customerId,
    payments: [d.payments.single.markVerified()],
  );
  final e = make('e', t(15), latte, latteSize).voided('Wrong order');

  final summary = MoneySummary.compute(
    start: start,
    end: end,
    float: const Money.pesos(1000),
    orders: [a, b, c, dVerified, e],
    movements: [
      CashMovement(
        kind: CashMovementKind.payOut,
        amount: const Money.pesos(50),
        at: t(9, 30),
        reason: 'Ice',
      ),
      CashMovement(
        kind: CashMovementKind.cashIn,
        amount: const Money.pesos(200),
        at: t(10),
        reason: 'Coins for change',
      ),
      CashMovement(
        kind: CashMovementKind.safeDrop,
        amount: const Money.pesos(500),
        at: t(16),
        reason: 'To safe',
      ),
    ],
    refunds: [
      Refund(
        orderId: 'a',
        method: PaymentMethod.cash,
        amount: const Money.pesos(20),
        at: t(16, 30),
        reason: 'Less ice complaint',
      ),
    ],
  );

  test('sales count every order made today that is not voided', () {
    expect(summary.sales, const Money.pesos(175 + 220 + 350));
  });

  test('collected includes old balances paid today', () {
    expect(summary.collected, const Money.pesos(175 + 220 + 100 + 220));
    expect(summary.collectedFromEarlier, const Money.pesos(220));
  });

  test('unpaid shows what is still owed', () {
    expect(summary.newUnpaid, const Money.pesos(250));
    expect(summary.outstanding, const Money.pesos(250));
  });

  test('expected cash on hand adds up', () {
    // 1000 float + 275 cash sales + 200 in − 50 out − 500 to safe − 20 refund
    expect(summary.cash.cashSales, const Money.pesos(275));
    expect(summary.cash.expected, const Money.pesos(905));
    expect(
      summary.cash.difference(const Money.pesos(900)),
      const Money.pesos(-5),
    );
  });

  test('totals per payment method, with refunds and unchecked references', () {
    final byId = {for (final m in summary.byMethod) m.method.id: m};
    expect(byId.keys, containsAll(['cash', 'gcash', 'maya']));
    expect(byId['cash']!.count, 2);
    expect(byId['cash']!.amount, const Money.pesos(275));
    expect(byId['cash']!.net, const Money.pesos(255));
    expect(byId['gcash']!.amount, const Money.pesos(220));
    expect(byId['gcash']!.unchecked, 1);
    expect(byId['maya']!.unchecked, 0);
    expect(summary.uncheckedReferences, 1);
  });

  test('estimated fees use the method fee rate', () {
    const gcash = PaymentMethod(
      id: 'gcash',
      name: 'GCash',
      kind: PaymentKind.eWallet,
      feeBasisPoints: 230,
    );
    const total = MethodTotal(
      method: gcash,
      count: 1,
      amount: Money.pesos(1000),
      refunded: Money.zero,
      unchecked: 0,
    );
    expect(total.estimatedFee, const Money.pesos(23));
    expect(total.estimatedReceived, const Money.pesos(977));
  });

  test('yesterday still showed Ben owing before he paid', () {
    final yesterday = MoneySummary.compute(
      start: businessDay.startOf(DateTime(2026, 12, 10)),
      end: start,
      float: Money.zero,
      orders: [a, b, c, dVerified, e],
    );
    expect(yesterday.sales, const Money.pesos(220));
    expect(yesterday.collected, Money.zero);
    expect(yesterday.outstanding, const Money.pesos(220));
  });

  test('cash movements must be positive', () {
    expect(
      () => CashMovement(
        kind: CashMovementKind.payOut,
        amount: Money.zero,
        at: t(9),
        reason: 'x',
      ),
      throwsArgumentError,
    );
  });
}
