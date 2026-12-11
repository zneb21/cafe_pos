import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Money', () {
    test('formats pesos with grouping and centavos', () {
      expect(const Money.pesos(175).format(), '₱175.00');
      expect(const Money(123456789).format(), '₱1,234,567.89');
      expect(const Money(-4550).format(), '-₱45.50');
      expect(const Money(5).format(symbol: false), '0.05');
    });

    test('adds, subtracts and multiplies exactly', () {
      const latte = Money.pesos(175);
      const oat = Money.pesos(50);
      expect((latte + oat) * 3, const Money.pesos(675));
      expect(latte - oat, const Money.pesos(125));
      expect(Money.sum([latte, oat, Money.zero]), const Money.pesos(225));
    });

    test('scale rounds half away from zero', () {
      expect(const Money(5).scale(1, 2), const Money(3));
      expect(const Money(-5).scale(1, 2), const Money(-3));
      expect(const Money(4).scale(1, 2), const Money(2));
      expect(() => const Money(1).scale(1, 0), throwsArgumentError);
    });

    test('percent uses basis points', () {
      expect(const Money.pesos(200).percent(2000), const Money.pesos(40));
      expect(const Money(15625).percent(2000), const Money(3125));
    });

    test('split shares add back to the whole', () {
      final shares = const Money(10000).split(3);
      expect(shares, [const Money(3334), const Money(3333), const Money(3333)]);
      expect(Money.sum(shares), const Money(10000));
      expect(() => const Money(1).split(0), throwsArgumentError);
    });

    test('compares and has value equality', () {
      expect(const Money(1) < const Money(2), isTrue);
      expect(const Money.pesos(1), const Money(100));
      expect(const Money(100).hashCode, const Money.pesos(1).hashCode);
    });
  });
}
