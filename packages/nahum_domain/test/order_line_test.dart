import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

const iced16 = Variant(
  id: 'iced-16',
  name: 'Iced 16oz',
  price: Money.pesos(175),
);
const hot12 = Variant(id: 'hot-12', name: 'Hot 12oz', price: Money.pesos(175));
const nahumLatte = MenuItem(
  id: 'nahum-latte',
  name: 'Nahum Latte',
  categoryId: 'house-blends',
  variants: [iced16, hot12],
  modifierGroupIds: ['milk'],
);
const oat = Modifier(id: 'oat', name: 'Oat milk', price: Money.pesos(50));
const almond = Modifier(
  id: 'almond',
  name: 'Almond milk',
  price: Money.pesos(55),
);
const shot = Modifier(id: 'shot', name: 'Extra shot', price: Money.pesos(45));
const milk = ModifierGroup(id: 'milk', name: 'Milk', modifiers: [oat, almond]);

void main() {
  test('line price is variant plus modifiers times quantity', () {
    final line = OrderLine(
      item: nahumLatte,
      variant: iced16,
      modifiers: const [oat, shot],
      quantity: 2,
    );
    expect(line.unitPrice, const Money.pesos(270));
    expect(line.total, const Money.pesos(540));
    expect(line.copyWith(quantity: 1).total, const Money.pesos(270));
  });

  test('rejects a variant from another item and quantity below 1', () {
    const other = Variant(id: 'x', name: 'X', price: Money.pesos(1));
    expect(
      () => OrderLine(item: nahumLatte, variant: other),
      throwsArgumentError,
    );
    expect(
      () => OrderLine(item: nahumLatte, variant: iced16, quantity: 0),
      throwsArgumentError,
    );
  });

  test('finds a variant by id', () {
    expect(nahumLatte.variant('hot-12'), hot12);
    expect(() => nahumLatte.variant('nope'), throwsArgumentError);
  });

  group('validateSelection', () {
    test('accepts zero or one choice in an optional single group', () {
      expect(validateSelection(milk, const []), isNull);
      expect(validateSelection(milk, const [oat, shot]), isNull);
    });

    test('rejects too many choices', () {
      expect(
        validateSelection(milk, const [oat, almond]),
        'Choose only one milk.',
      );
    });

    test('rejects a missing required choice', () {
      const size = ModifierGroup(
        id: 'sugar',
        name: 'Sweetness',
        modifiers: [Modifier(id: 's50', name: '50%')],
        minSelected: 1,
      );
      expect(size.isRequired, isTrue);
      expect(validateSelection(size, const []), 'Choose a sweetness.');
    });
  });
}
