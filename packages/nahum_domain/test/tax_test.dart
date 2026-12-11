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
}
