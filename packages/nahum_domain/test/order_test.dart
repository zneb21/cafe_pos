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

Order order({
  String id = 'o1',
  int lattes = 1,
  PayLater? payLater,
  String? name,
  String? customerId,
}) => Order(
  id: id,
  number: 1,
  createdAt: DateTime(2026, 12, 11, 10),
  lines: [OrderLine(item: latte, variant: latteSize, quantity: lattes)],
  payLater: payLater,
  customerName: name,
  customerId: customerId,
);

final at = DateTime(2026, 12, 11, 10, 5);

void main() {
  test('a new order is open and owes its total', () {
    final o = order();
    expect(o.status, OrderStatus.open);
    expect(o.balance, const Money.pesos(175));
  });

  test('cash can be more than owed and gives change', () {
    final o = order().pay(
      paymentId: 'p1',
      method: PaymentMethod.cash,
      tendered: const Money.pesos(200),
      at: at,
    );
    expect(o.status, OrderStatus.paid);
    expect(o.payments.single.amount, const Money.pesos(175));
    expect(o.payments.single.change, const Money.pesos(25));
    expect(o.balance, Money.zero);
  });

  test('e-wallet payments cannot be more than owed', () {
    expect(
      () => order().pay(
        paymentId: 'p1',
        method: PaymentMethod.gcash,
        tendered: const Money.pesos(200),
        at: at,
        reference: '123',
      ),
      throwsArgumentError,
    );
  });

  test('split payments: part cash, part GCash', () {
    final o = order(lattes: 2)
        .pay(
          paymentId: 'p1',
          method: PaymentMethod.cash,
          tendered: const Money.pesos(100),
          at: at,
        )
        .pay(
          paymentId: 'p2',
          method: PaymentMethod.gcash,
          tendered: const Money.pesos(250),
          at: at,
          reference: '4455',
        );
    expect(o.status, OrderStatus.paid);
    expect(o.payments.map((p) => p.amount), const [
      Money.pesos(100),
      Money.pesos(250),
    ]);
  });

  test('paying an order that is already paid is refused', () {
    final o = order().pay(
      paymentId: 'p1',
      method: PaymentMethod.cash,
      tendered: const Money.pesos(175),
      at: at,
    );
    expect(
      () => o.pay(
        paymentId: 'p2',
        method: PaymentMethod.cash,
        tendered: const Money.pesos(1),
        at: at,
      ),
      throwsStateError,
    );
  });

  group('pay later', () {
    test('a tab needs a name and shows as unpaid, then part paid', () {
      expect(() => order(payLater: PayLater.tab), throwsArgumentError);
      final tab = order().savePayLater(PayLater.tab, customerName: 'Ana');
      expect(tab.status, OrderStatus.unpaid);
      final part = tab.pay(
        paymentId: 'p1',
        method: PaymentMethod.cash,
        tendered: const Money.pesos(100),
        at: at,
      );
      expect(part.status, OrderStatus.partlyPaid);
      expect(part.balance, const Money.pesos(75));
    });

    test('charging to an account needs a customer record', () {
      expect(
        () => order().savePayLater(PayLater.account, customerName: 'Ben'),
        throwsArgumentError,
      );
      final o = order().savePayLater(
        PayLater.account,
        customerName: 'Ben',
        customerId: 'c-ben',
      );
      expect(o.payLater, PayLater.account);
    });
  });

  group('voiding', () {
    test('needs a reason and clears the balance', () {
      expect(() => order().voided(' '), throwsArgumentError);
      final v = order().voided('Customer changed mind');
      expect(v.status, OrderStatus.voided);
      expect(v.balance, Money.zero);
    });

    test('is refused while payments remain', () {
      final paid = order().pay(
        paymentId: 'p1',
        method: PaymentMethod.cash,
        tendered: const Money.pesos(175),
        at: at,
      );
      expect(() => paid.voided('Mistake'), throwsStateError);
    });
  });

  test('a balance payment clears the oldest orders first', () {
    Order owed(String id, int day, int lattes) => Order(
      id: id,
      number: day,
      createdAt: DateTime(2026, 12, day),
      lines: [OrderLine(item: latte, variant: latteSize, quantity: lattes)],
      payLater: PayLater.account,
      customerName: 'Ben',
      customerId: 'c-ben',
    );
    final allocation = allocateOldestFirst([
      owed('newer', 10, 1),
      owed('older', 8, 2),
    ], const Money.pesos(400));
    expect(allocation, {
      'older': const Money.pesos(350),
      'newer': const Money.pesos(50),
    });
  });

  test('unpaid ages fall into the right groups', () {
    expect(UnpaidAge.of(0), UnpaidAge.today);
    expect(UnpaidAge.of(1), UnpaidAge.week);
    expect(UnpaidAge.of(7), UnpaidAge.week);
    expect(UnpaidAge.of(8), UnpaidAge.month);
    expect(UnpaidAge.of(31), UnpaidAge.older);
  });

  test('payment methods report whether they carry a reference', () {
    expect(PaymentKind.cash.hasReference, isFalse);
    expect(PaymentKind.eWallet.hasReference, isTrue);
    expect(PaymentMethod.defaults.map((m) => m.name), [
      'Cash',
      'GCash',
      'Maya',
      'Card',
      'Bank transfer',
    ]);
  });
}
