import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

void main() {
  test('splitVat takes 12% VAT out of an inclusive price', () {
    final split = splitVat(const Money.pesos(112));
    expect(split.net, const Money.pesos(100));
    expect(split.vat, const Money.pesos(12));
  });

  test('a regular bill shows VATable sales and VAT', () {
    final bill = computeBill(grossSales: const Money.pesos(175));
    expect(bill.vatableSales, const Money(15625));
    expect(bill.vatAmount, const Money(1875));
    expect(bill.specialDiscount, Money.zero);
    expect(bill.amountDue, const Money.pesos(175));
  });

  test('a senior citizen alone: VAT removed, then 20% off', () {
    final bill = computeBill(
      grossSales: const Money.pesos(175),
      eligibleGross: const Money.pesos(175),
    );
    expect(bill.vatableSales, Money.zero);
    expect(bill.vatExemptSales, const Money(15625));
    expect(bill.vatExemption, const Money(1875));
    expect(bill.specialDiscount, const Money(3125));
    expect(bill.amountDue, const Money.pesos(125));
  });

  test('a group bill discounts only the eligible share', () {
    final share = groupEligibleShare(
      sharedGross: const Money.pesos(350),
      eligibleDiners: 1,
      totalDiners: 2,
    );
    expect(share, const Money.pesos(175));
    final bill = computeBill(
      grossSales: const Money.pesos(350),
      eligibleGross: share,
    );
    expect(bill.vatableSales, const Money(15625));
    expect(bill.vatAmount, const Money(1875));
    expect(bill.specialDiscount, const Money(3125));
    expect(bill.amountDue, const Money.pesos(300));
  });

  test('every centavo of the bill is accounted for', () {
    for (final gross in [1, 99, 10001, 54321, 999999]) {
      final bill = computeBill(
        grossSales: Money(gross),
        eligibleGross: Money(gross ~/ 3),
      );
      expect(
        bill.amountDue + bill.specialDiscount + bill.vatExemption,
        bill.grossSales,
        reason: 'gross $gross',
      );
      expect(
        bill.vatableSales +
            bill.vatAmount +
            bill.vatExemptSales +
            bill.vatExemption,
        bill.grossSales,
        reason: 'gross $gross',
      );
    }
  });

  test('a non-VAT cafe takes 20% off the eligible share only', () {
    final bill = computeBill(
      grossSales: const Money.pesos(300),
      eligibleGross: const Money.pesos(100),
      vatStatus: VatStatus.nonVat,
    );
    expect(bill.vatAmount, Money.zero);
    expect(bill.specialDiscount, const Money.pesos(20));
    expect(bill.amountDue, const Money.pesos(280));
  });

  test('rejects an eligible amount outside the bill', () {
    expect(
      () => computeBill(
        grossSales: const Money.pesos(100),
        eligibleGross: const Money.pesos(101),
      ),
      throwsArgumentError,
    );
    expect(
      () => groupEligibleShare(
        sharedGross: const Money.pesos(100),
        eligibleDiners: 3,
        totalDiners: 2,
      ),
      throwsArgumentError,
    );
  });

  test('discount types carry receipt codes', () {
    expect(SpecialDiscountType.seniorCitizen.code, 'SC');
    expect(SpecialDiscountType.pwd.code, 'PWD');
  });

  group('a national athlete (NAAC)', () {
    StatutoryDiscount naac({
      int rule = StatutoryDiscount.currentRule,
      List<SpecialDiscountType> also = const [],
    }) => StatutoryDiscount(
      ruleVersion: rule,
      holders: [
        for (final t in [SpecialDiscountType.naac, ...also])
          DiscountHolder(type: t, idNumber: t.code, name: t.label),
      ],
    );
    const tray = Variant(id: 'v', name: 'One', price: Money.pesos(1120));
    final lines = [
      OrderLine(
        item: const MenuItem(
          id: 'tray',
          name: 'Party tray',
          categoryId: 'c',
          variants: [tray],
        ),
        variant: tray,
      ),
    ];

    test('gets 20% off but still pays VAT on the discounted price', () {
      final bill = billFor(lines, naac());
      expect(bill.specialDiscount, const Money.pesos(200));
      expect(bill.vatableSales, const Money.pesos(800));
      expect(bill.vatAmount, const Money.pesos(96));
      expect(bill.vatExemptSales, Money.zero);
      expect(bill.vatOnDiscount, const Money.pesos(24));
      expect(bill.amountDue, const Money.pesos(896));
    });

    test('orders from before the correction keep what was charged', () {
      expect(billFor(lines, naac(rule: 1)).amountDue, const Money.pesos(800));
    });

    test('sharing with a senior: only the senior\'s half loses its VAT', () {
      final bill = billFor(
        lines,
        naac(also: [SpecialDiscountType.seniorCitizen]),
      );
      expect(bill.vatExemptSales, const Money.pesos(500));
      expect(bill.amountDue, const Money.pesos(448 + 400));
    });

    test('at a non-VAT café it is simply 20% off', () {
      final bill = billFor(lines, naac(), vatStatus: VatStatus.nonVat);
      expect(bill.amountDue, const Money.pesos(896));
      expect(bill.vatOnDiscount, Money.zero);
    });

    test('every bill adds up, whatever the price', () {
      for (var c = 1; c < 60000; c += 137) {
        for (final kept in [0, c ~/ 3, c]) {
          final b = computeBill(
            grossSales: Money(c + 5000),
            eligibleGross: Money(c),
            eligibleWithVat: Money(kept),
            otherDiscount: const Money(700),
          );
          expect(
            b.grossSales -
                b.vatExemption -
                b.specialDiscount -
                b.otherDiscount -
                b.vatOnDiscount,
            b.amountDue,
          );
        }
      }
    });
  });
}
