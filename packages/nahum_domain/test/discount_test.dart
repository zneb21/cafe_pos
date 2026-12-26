import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

const latteV = Variant(id: 'i16', name: 'Iced 16oz', price: Money.pesos(175));
const latte = MenuItem(
  id: 'latte',
  name: 'Nahum Latte',
  categoryId: 'c',
  variants: [latteV],
);
const pastaV = Variant(id: 'one', name: 'Regular', price: Money.pesos(220));
const pasta = MenuItem(
  id: 'pasta',
  name: 'Italian Carbonara',
  categoryId: 'p',
  variants: [pastaV],
);

DiscountHolder senior([String id = 'SC-001']) => DiscountHolder(
  type: SpecialDiscountType.seniorCitizen,
  idNumber: id,
  name: 'Lola Remedios',
);

Order orderOf(List<OrderLine> lines, {OrderDiscount? discount}) => Order(
  id: 'o',
  number: 1,
  createdAt: DateTime(2026, 12, 11, 10),
  lines: lines,
  discount: discount,
);

void main() {
  group('senior citizen and PWD', () {
    test('a senior alone: VAT out, then 20% off the whole order', () {
      final o = orderOf([
        OrderLine(item: latte, variant: latteV),
      ], discount: StatutoryDiscount(holders: [senior()]));
      expect(o.subtotal, const Money.pesos(175));
      expect(o.bill.vatExemptSales, const Money(15625));
      expect(o.bill.vatExemption, const Money(1875));
      expect(o.bill.specialDiscount, const Money(3125));
      expect(o.total, const Money.pesos(125));
    });

    test('one senior among four sharing: a quarter of the bill', () {
      final o = orderOf([
        OrderLine(item: latte, variant: latteV, quantity: 4),
      ], discount: StatutoryDiscount(holders: [senior()], diners: 4));
      // 525 regular + 175 → 156.25 less 31.25.
      expect(o.bill.vatableSales, const Money(46875));
      expect(o.bill.vatAmount, const Money(5625));
      expect(o.total, const Money.pesos(650));
    });

    test('two seniors among three sharing', () {
      final o = orderOf(
        [
          OrderLine(item: pasta, variant: pastaV, quantity: 2),
          OrderLine(item: latte, variant: latteV),
        ],
        discount: StatutoryDiscount(
          holders: [senior('SC-1'), senior('SC-2')],
          diners: 3,
        ),
      );
      expect(o.subtotal, const Money.pesos(615));
      // Eligible 410.00 → 366.07 net, 73.21 off; regular 205.00.
      expect(o.bill.vatExemptSales, const Money(36607));
      expect(o.bill.specialDiscount, const Money(7321));
      expect(o.total, const Money(20500 + 36607 - 7321));
    });

    test('a senior paying only for their own items', () {
      final o = orderOf([
        OrderLine(item: latte, variant: latteV),
        OrderLine(item: pasta, variant: pastaV),
      ], discount: StatutoryDiscount(holders: [senior()], lineIndexes: [0]));
      expect(o.bill.vatableSales, const Money(19643));
      expect(o.total, const Money.pesos(220 + 125));
    });

    test('a PWD gets the same treatment', () {
      final o = orderOf(
        [OrderLine(item: pasta, variant: pastaV)],
        discount: StatutoryDiscount(
          holders: [
            DiscountHolder(
              type: SpecialDiscountType.pwd,
              idNumber: ' PWD-77 ',
              name: ' Ben ',
            ),
          ],
        ),
      );
      expect(o.total, const Money(15714));
      final holder = (o.discount! as StatutoryDiscount).holders.single;
      expect(holder.idNumber, 'PWD-77');
      expect(holder.name, 'Ben');
    });

    test('the ID number and name may be left out', () {
      final unknown = DiscountHolder(type: SpecialDiscountType.pwd);
      expect(unknown.label, 'PWD ID');
      expect(
        DiscountHolder(type: SpecialDiscountType.pwd, name: ' Ben ').label,
        'PWD ID  ·  Ben',
      );
      final given = orderOf([
        OrderLine(item: latte, variant: latte.variants.first),
      ], discount: StatutoryDiscount(holders: [senior()]));
      final left = orderOf(
        [OrderLine(item: latte, variant: latte.variants.first)],
        discount: StatutoryDiscount(
          holders: [DiscountHolder(type: SpecialDiscountType.seniorCitizen)],
        ),
      );
      expect(left.total, given.total);
    });

    test('a discount needs someone, and enough people at the table', () {
      expect(() => StatutoryDiscount(holders: []), throwsArgumentError);
      expect(
        () => StatutoryDiscount(holders: [senior(), senior()], diners: 1),
        throwsArgumentError,
      );
    });

    test('items that are not on the order are refused', () {
      expect(
        () => orderOf([
          OrderLine(item: latte, variant: latteV),
        ], discount: StatutoryDiscount(holders: [senior()], lineIndexes: [3])),
        throwsRangeError,
      );
    });
  });

  group('promos and other discounts', () {
    test('10% off: VAT is worked out on the lower price', () {
      final o = orderOf(
        [OrderLine(item: latte, variant: latteV)],
        discount: ManualDiscount(
          kind: ManualDiscountKind.promo,
          reason: 'Rainy day promo',
          percentBasisPoints: 1000,
        ),
      );
      expect(o.bill.otherDiscount, const Money(1750));
      expect(o.total, const Money(15750));
      expect(o.bill.vatableSales + o.bill.vatAmount, const Money(15750));
    });

    test('a fixed amount is never more than the bill', () {
      final meal = ManualDiscount(
        kind: ManualDiscountKind.employeeMeal,
        reason: 'Staff lunch',
        amount: const Money.pesos(500),
      );
      final o = orderOf([
        OrderLine(item: pasta, variant: pastaV),
      ], discount: meal);
      expect(o.total, Money.zero);
    });

    test('a reason is optional; one of percent or amount is not', () {
      final d = ManualDiscount(
        kind: ManualDiscountKind.promo,
        percentBasisPoints: 1000,
      );
      expect(d.label, ManualDiscountKind.promo.label);
      expect(
        () => ManualDiscount(kind: ManualDiscountKind.other, reason: 'x'),
        throwsArgumentError,
      );
      expect(
        () => ManualDiscount(
          kind: ManualDiscountKind.other,
          reason: 'x',
          percentBasisPoints: 500,
          amount: const Money.pesos(5),
        ),
        throwsArgumentError,
      );
    });
  });

  test('the discount is set before paying, and payments use the new total', () {
    final o = orderOf([
      OrderLine(item: latte, variant: latteV),
    ]).withDiscount(StatutoryDiscount(holders: [senior()]));
    final paid = o.pay(
      paymentId: 'p',
      method: PaymentMethod.cash,
      tendered: const Money.pesos(200),
      at: DateTime(2026, 12, 11, 10, 1),
    );
    expect(paid.status, OrderStatus.paid);
    expect(paid.payments.single.change, const Money.pesos(75));
    expect(() => paid.withDiscount(null), throwsStateError);
    expect(o.withDiscount(null).total, const Money.pesos(175));
  });
}
