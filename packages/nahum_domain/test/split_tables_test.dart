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
  name: 'Carbonara',
  categoryId: 'p',
  variants: [pastaV],
);
final at = DateTime(2026, 12, 11, 10);

Order order(String id, int number, List<OrderLine> lines) =>
    Order(id: id, number: number, createdAt: at, lines: lines, tableId: 't1');

void main() {
  group('splitting a bill', () {
    test('equal shares add up exactly, larger ones first', () {
      expect(splitEqually(const Money.pesos(100), 3), [
        const Money(3334),
        const Money(3333),
        const Money(3333),
      ]);
      expect(splitEqually(const Money.pesos(395), 2), [
        const Money(19750),
        const Money(19750),
      ]);
      expect(() => splitEqually(const Money.pesos(1), 0), throwsArgumentError);
    });

    test('an item share follows the discount, so shares add to the total', () {
      final o = order('a', 1, [
        OrderLine(item: latte, variant: latteV),
        OrderLine(item: pasta, variant: pastaV),
      ]).withDiscount(
        ManualDiscount(
          kind: ManualDiscountKind.promo,
          reason: 'Half off',
          percentBasisPoints: 5000,
        ),
      );
      expect(itemsShare(o, [0]), const Money(8750));
      expect(itemsShare(o, [1]), const Money(11000));
      expect(itemsShare(o, [0, 1]), o.total);
    });

    test('paying a part gives change on that part only', () {
      final o = order('a', 1, [OrderLine(item: pasta, variant: pastaV)]);
      final part = o.pay(
        paymentId: 'p1',
        method: PaymentMethod.cash,
        tendered: const Money.pesos(500),
        at: at,
        portion: const Money.pesos(110),
      );
      expect(part.paid, const Money.pesos(110));
      expect(part.payments.single.change, const Money.pesos(390));
      expect(part.status, OrderStatus.partlyPaid);
      expect(
        () => part.pay(
          paymentId: 'p2',
          method: PaymentMethod.gcash,
          tendered: const Money.pesos(111),
          at: at,
          portion: const Money.pesos(110),
        ),
        throwsArgumentError,
      );
      final done = part.pay(
        paymentId: 'p2',
        method: PaymentMethod.gcash,
        tendered: const Money.pesos(110),
        at: at,
        portion: const Money.pesos(500), // capped at what is left
      );
      expect(done.status, OrderStatus.paid);
    });
  });

  group('saved orders and tables', () {
    test('items can be added before any payment; type and table stay', () {
      final o = order('a', 1, [
        OrderLine(item: latte, variant: latteV),
      ]).withPrep(PrepStage.ready, at);
      final more = o.withLines([
        ...o.lines,
        OrderLine(item: pasta, variant: pastaV),
      ], type: OrderType.takeOut);
      expect(more.total, const Money.pesos(395));
      expect(more.type, OrderType.takeOut);
      expect(more.tableId, 't1');
      expect(() => o.withLines(const []), throwsArgumentError);
      final paid = more.pay(
        paymentId: 'p',
        method: PaymentMethod.cash,
        tendered: const Money.pesos(395),
        at: at,
      );
      expect(() => paid.withLines(o.lines), throwsStateError);
    });

    test("a table's unpaid orders combine into one bill", () {
      final a = order('a', 1, [OrderLine(item: latte, variant: latteV)]);
      final b = order('b', 2, [OrderLine(item: pasta, variant: pastaV)]);
      final both = a.combinedWith(b);
      expect(both.id, 'a');
      expect(both.lines, hasLength(2));
      expect(both.total, const Money.pesos(395));
      expect(() => a.combinedWith(a), throwsArgumentError);
      final paidB = b.pay(
        paymentId: 'p',
        method: PaymentMethod.cash,
        tendered: const Money.pesos(220),
        at: at,
      );
      expect(() => a.combinedWith(paidB), throwsStateError);
      expect(a.atTable('t2').tableId, 't2');
    });

    test('a table shows spend, unpaid and how far from the minimum', () {
      final table = CafeTable(
        id: 't1',
        name: ' Study 1 ',
        area: TableArea.studyCorner,
        seats: 4,
        minimumSpend: const Money.pesos(300),
      );
      expect(table.name, 'Study 1');
      final status = TableStatus(
        table: table,
        session: TableSession(id: 's', tableId: 't1', startedAt: at),
        orders: [
          order('a', 1, [OrderLine(item: pasta, variant: pastaV)]),
        ],
      );
      expect(status.isFree, isFalse);
      expect(status.spent, const Money.pesos(220));
      expect(status.unpaid, const Money.pesos(220));
      expect(status.belowMinimum, const Money.pesos(80));
      expect(status.settled, isFalse);
      expect(
        formatSeated(
          status.session!.seatedFor(at.add(const Duration(minutes: 65))),
        ),
        '1 h 05 min',
      );
      expect(formatSeated(const Duration(minutes: 12)), '12 min');
      expect(
        () => CafeTable(id: 'x', name: ' ', area: TableArea.indoor),
        throwsArgumentError,
      );
    });
  });
}
