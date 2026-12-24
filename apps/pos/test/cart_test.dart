import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_pos/data/providers.dart';
import 'package:nahum_pos/features/register/cart.dart';
import 'package:nahum_pos/features/register/payment.dart';

const iced16 = Variant(id: 'i16', name: 'Iced 16oz', price: Money.pesos(175));
const latte = MenuItem(
  id: 'nahum-latte',
  name: 'Nahum Latte',
  categoryId: 'house-blends',
  variants: [iced16],
);
const oat = Modifier(id: 'oat', name: 'Oat milk', price: Money.pesos(50));

void main() {
  late ProviderContainer container;
  Cart cart() => container.read(cartProvider.notifier);
  CartState state() => container.read(cartProvider);

  setUp(() {
    final db = PosDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
  });
  tearDown(() => container.dispose());

  test('adding the same choice twice merges into one line', () {
    cart().add(OrderLine(item: latte, variant: iced16));
    cart().add(OrderLine(item: latte, variant: iced16));
    cart().add(OrderLine(item: latte, variant: iced16, modifiers: [oat]));
    expect(state().lines, hasLength(2));
    expect(state().lines.first.quantity, 2);
    expect(state().itemCount, 3);
    expect(state().total, const Money.pesos(175 * 3 + 50));
  });

  test('quantity 0 removes; removed lines can be put back', () {
    cart().add(OrderLine(item: latte, variant: iced16));
    cart().setQuantity(0, 0);
    expect(state().isEmpty, isTrue);
    cart().add(OrderLine(item: latte, variant: iced16));
    final removed = cart().removeAt(0);
    cart().insertAt(0, removed);
    expect(state().lines.single.item.id, 'nahum-latte');
  });

  test('the bill shows the VAT inside the total', () {
    cart().add(OrderLine(item: latte, variant: iced16));
    expect(state().bill.vatAmount, const Money(1875));
  });

  test('quick cash offers exact then round amounts without repeats', () {
    expect(quickCashAmounts(const Money.pesos(175)), const [
      Money.pesos(175),
      Money.pesos(200),
      Money.pesos(500),
      Money.pesos(1000),
    ]);
    expect(quickCashAmounts(const Money.pesos(100)), const [
      Money.pesos(100),
      Money.pesos(500),
      Money.pesos(1000),
    ]);
    expect(quickCashAmounts(Money.zero), isEmpty);
  });
}
