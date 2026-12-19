import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

const latteV = Variant(id: 'i16', name: 'Iced 16oz', price: Money.pesos(175));
const latte = MenuItem(
  id: 'latte',
  name: 'Nahum Latte',
  categoryId: 'c',
  variants: [latteV],
);
final at = DateTime(2026, 12, 11, 10);
final later = DateTime(2026, 12, 11, 11);

Order paidSplit() => Order(
      id: 'o',
      number: 7,
      createdAt: at,
      lines: [OrderLine(item: latte, variant: latteV, quantity: 2)],
    )
    .pay(
      paymentId: 'p1',
      method: PaymentMethod.cash,
      tendered: const Money.pesos(200),
      at: at,
    )
    .pay(
      paymentId: 'p2',
      method: PaymentMethod.gcash,
      tendered: const Money.pesos(150),
      at: at,
    );

void main() {
  test('money comes back the way it was paid', () {
    final o = paidSplit();
    expect(o.refundableBy(PaymentMethod.cash), const Money.pesos(200));
    expect(o.refundableBy(PaymentMethod.gcash), const Money.pesos(150));
    final r = o.refund(
      method: PaymentMethod.gcash,
      amount: const Money.pesos(50),
      at: later,
      reason: 'Spilled drink',
    );
    expect(r.refunded, const Money.pesos(50));
    expect(r.netPaid, const Money.pesos(300));
    expect(r.refundableBy(PaymentMethod.gcash), const Money.pesos(100));
    // A partial refund does not make the customer owe money.
    expect(r.balance, Money.zero);
    expect(r.status, OrderStatus.paid);
    expect(
      () => r.refund(
        method: PaymentMethod.gcash,
        amount: const Money.pesos(101),
        at: later,
        reason: 'x',
      ),
      throwsArgumentError,
    );
    expect(
      () => r.refund(
        method: PaymentMethod.maya,
        amount: const Money.pesos(1),
        at: later,
        reason: 'x',
      ),
      throwsArgumentError,
    );
    expect(
      () => r.refund(
        method: PaymentMethod.cash,
        amount: const Money.pesos(1),
        at: later,
        reason: ' ',
      ),
      throwsArgumentError,
    );
  });

  test('voiding a paid order refunds every method first', () {
    final o = paidSplit().refund(
      method: PaymentMethod.cash,
      amount: const Money.pesos(20),
      at: later,
      reason: 'Wrong size',
    );
    final v = o.voidWithRefunds('Order made by mistake', at: later);
    expect(v.isVoided, isTrue);
    expect(v.netPaid, Money.zero);
    final newRefunds = v.refunds.skip(1).toList();
    expect(newRefunds.map((r) => r.method.id), ['cash', 'gcash']);
    expect(newRefunds.map((r) => r.amount), [
      const Money.pesos(180),
      const Money.pesos(150),
    ]);
    expect(newRefunds.every((r) => r.reason == 'Order made by mistake'), true);
  });

  test('an unpaid order is voided without refunds', () {
    final o = Order(
      id: 'u',
      number: 8,
      createdAt: at,
      lines: [OrderLine(item: latte, variant: latteV)],
    ).savePayLater(PayLater.tab, customerName: 'Joy');
    final v = o.voidWithRefunds('Customer left', at: later);
    expect(v.status, OrderStatus.voided);
    expect(v.refunds, isEmpty);
    expect(() => v.voidWithRefunds('again', at: later), throwsStateError);
  });

  test('the activity log keeps who did it and who allowed it', () {
    final e = AuditEntry(
      at: later,
      action: AuditAction.orderVoided,
      detail: '  Order #7: made by mistake ',
      staffId: 'cashier',
      approvedById: 'owner',
      orderId: 'o',
      amount: const Money.pesos(350),
    );
    expect(e.detail, 'Order #7: made by mistake');
    expect(e.action.label, 'Voided an order');
  });
}
