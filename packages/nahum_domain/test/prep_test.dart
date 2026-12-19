import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

const iced = Variant(id: 'i16', name: 'Iced 16oz', price: Money.pesos(175));
const hot = Variant(id: 'h12', name: 'Hot 12oz', price: Money.pesos(150));
const latte = MenuItem(
  id: 'latte',
  name: 'Spanish Latte',
  categoryId: 'c',
  variants: [iced, hot],
);
const pastaV = Variant(id: 'one', name: 'Regular', price: Money.pesos(220));
const pasta = MenuItem(
  id: 'pasta',
  name: 'Carbonara',
  categoryId: 'p',
  station: Station.kitchen,
  variants: [pastaV],
);
const oat = Modifier(id: 'oat', name: 'Oat milk', price: Money.pesos(50));
const shot = Modifier(id: 'shot', name: 'Extra shot', price: Money.pesos(40));

Order order(String id, List<OrderLine> lines) => Order(
  id: id,
  number: 1,
  createdAt: DateTime(2026, 12, 11, 10),
  lines: lines,
);

void main() {
  test('stages move forward and back, and stay put at the ends', () {
    expect(PrepStage.queued.next, PrepStage.making);
    expect(PrepStage.ready.next, PrepStage.done);
    expect(PrepStage.done.next, PrepStage.done);
    expect(PrepStage.making.previous, PrepStage.queued);
    expect(PrepStage.queued.previous, PrepStage.queued);
    expect(PrepStage.queued.label, 'New');
  });

  test('a new order is queued; moving it keeps everything else', () {
    final o = order('a', [OrderLine(item: latte, variant: iced)]);
    expect(o.prepStage, PrepStage.queued);
    final at = DateTime(2026, 12, 11, 10, 3);
    final moved = o.withPrep(PrepStage.making, at);
    expect(moved.prepStage, PrepStage.making);
    expect(moved.prepAt, at);
    expect(moved.total, o.total);
    final paid = moved.pay(
      paymentId: 'p',
      method: PaymentMethod.cash,
      tendered: const Money.pesos(200),
      at: at,
    );
    expect(paid.prepStage, PrepStage.making);
  });

  test('identical drinks are grouped across orders, extras in any order', () {
    final groups = groupIdentical([
      order('a', [
        OrderLine(item: latte, variant: iced, quantity: 2),
        OrderLine(item: pasta, variant: pastaV),
      ]),
      order('b', [
        OrderLine(item: latte, variant: hot),
        OrderLine(item: latte, variant: iced, modifiers: [oat, shot]),
      ]),
      order('c', [
        OrderLine(item: latte, variant: iced),
        OrderLine(item: latte, variant: iced, modifiers: [shot, oat]),
      ]),
    ]);
    expect(
      [
        for (final g in groups)
          '${g.quantity}× ${g.sample.variant.name}'
              '${g.sample.modifiers.isEmpty ? '' : ' +'}',
      ],
      ['3× Iced 16oz', '2× Iced 16oz +', '1× Regular', '1× Hot 12oz'],
    );
  });

  test('grouping can be limited to one station', () {
    final groups = groupIdentical([
      order('a', [
        OrderLine(item: latte, variant: iced),
        OrderLine(item: pasta, variant: pastaV, quantity: 3),
      ]),
    ], where: (l) => l.item.station == Station.kitchen);
    expect(groups.single.quantity, 3);
    expect(groups.single.sample.item.name, 'Carbonara');
  });
}
