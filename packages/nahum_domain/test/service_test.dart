import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

const _iced = Variant(id: 'i', name: 'Iced', price: Money.pesos(175));
const _latte = MenuItem(
  id: 'latte',
  name: 'Latte',
  categoryId: 'coffee',
  variants: [_iced],
  modifierGroupIds: ['milk'],
);
const _americano = MenuItem(
  id: 'americano',
  name: 'Americano',
  categoryId: 'coffee',
  variants: [Variant(id: 'a', name: 'Iced', price: Money.pesos(120))],
);
const _cookie = MenuItem(
  id: 'cookie',
  name: 'Cookie',
  categoryId: 'pastry',
  station: Station.pastry,
  variants: [Variant(id: 'c', name: 'One', price: Money.pesos(250))],
);
const _oat = Modifier(id: 'oat', name: 'Oat milk', price: Money.pesos(50));

final _at = DateTime(2026, 12, 11, 15);

Order _order(
  String id,
  List<OrderLine> lines, {
  int day = 11,
  OrderDiscount? discount,
  String? customerId = 'ana',
}) => Order(
  id: id,
  number: 1,
  createdAt: DateTime(2026, 12, day, 15),
  lines: lines,
  discount: discount,
  customerId: customerId,
  customerName: 'Ana',
);

OrderLine _line(MenuItem item, {int n = 1, List<Modifier> mods = const []}) =>
    OrderLine(
      item: item,
      variant: item.variants.first,
      quantity: n,
      modifiers: mods,
    );

Order _paid(Order o) => o.pay(
  paymentId: 'p-${o.id}',
  method: PaymentMethod.cash,
  tendered: o.balance,
  at: _at,
);

void main() {
  group('stamps and free drinks', () {
    test('one stamp for each paid drink, none for food or free drinks', () {
      final o = _order('o', [_line(_latte, n: 2), _line(_cookie)]);
      expect(stampsEarned(o), 0, reason: 'not paid yet');
      expect(stampsEarned(_paid(o)), 2);

      final free = _order('f', [
        _line(_latte, n: 2),
      ], discount: freeDrink([_line(_latte, n: 2)], _card));
      expect(stampsEarned(_paid(free)), 1);
    });

    test('the free drink is the dearest one, with its add-ons', () {
      final lines = [
        _line(_americano),
        _line(_latte, mods: [_oat]),
        _line(_cookie),
      ];
      expect(freeDrink(lines, _card)!.amount, const Money.pesos(225));
      expect(freeDrink([_line(_cookie)], _card), isNull);
    });

    test('an order of one free drink is settled with nothing to pay', () {
      final o = _order('f', [
        _line(_latte),
      ], discount: freeDrink([_line(_latte)], _card));
      expect(o.total, Money.zero);
      expect(o.status, OrderStatus.paid);
      expect(o.isSettled, isTrue);
    });
  });

  group('birthdays', () {
    test('around the day, also over New Year', () {
      final b = Birthday(1, 1);
      expect(b.isNear(DateTime(2026, 12, 30)), isTrue);
      expect(b.isNear(DateTime(2027, 1, 4)), isTrue);
      expect(b.isNear(DateTime(2027, 1, 5)), isFalse);
      expect(Birthday.parse('02-29').toString(), '02-29');
    });

    test('a treat is given once a year', () {
      CustomerCard card(DateTime? last) => CustomerCard(
        customer: Customer(
          id: 'a',
          name: 'Ana',
          agreedAt: DateTime(2025),
          birthday: Birthday(12, 11),
        ),
        lastTreat: last,
      );
      expect(card(null).treatIsDue(_at), isTrue);
      expect(card(DateTime(2025, 12, 10)).treatIsDue(_at), isTrue);
      expect(card(DateTime(2026, 12, 9)).treatIsDue(_at), isFalse);
    });
  });

  group('accounts', () {
    test('the limit counts what is already owed', () {
      final c = Customer(
        id: 'a',
        name: 'Ana',
        agreedAt: _at,
        canCharge: true,
        creditLimit: const Money.pesos(500),
      );
      expect(
        c.cannotCharge(const Money.pesos(200), owed: const Money.pesos(300)),
        isNull,
      );
      expect(
        c.cannotCharge(const Money.pesos(201), owed: const Money.pesos(300)),
        isNotNull,
      );
    });

    test('one payment clears the oldest orders first', () {
      final orders = [
        for (final d in [9, 5, 7])
          _order('o$d', [
            _line(_latte),
          ], day: d).savePayLater(PayLater.account, customerName: 'Ana'),
      ];
      var n = 0;
      final paid = settleOldestFirst(
        orders,
        amount: const Money.pesos(200),
        tendered: const Money.pesos(500),
        method: PaymentMethod.cash,
        at: _at,
        newId: () => 'p${n++}',
      );
      expect(paid.map((o) => o.id), ['o5', 'o7']);
      expect(paid.first.balance, Money.zero);
      expect(paid.last.balance, const Money.pesos(150));
      expect(
        Money.sum([
          for (final o in paid)
            for (final p in o.payments) p.change,
        ]),
        const Money.pesos(300),
      );
    });

    test('a debt given up on is not money received', () {
      final o = _order('o', [
        _line(_latte),
      ]).savePayLater(PayLater.tab, customerName: 'Ana');
      final off = o.writeOff(paymentId: 'w', reason: 'Gone', at: _at);
      expect(off.balance, Money.zero);
      expect(off.isWrittenOff, isTrue);
      final s = MoneySummary.compute(
        start: DateTime(2026, 12, 11, 5),
        end: DateTime(2026, 12, 12, 5),
        float: Money.zero,
        orders: [off],
      );
      expect(s.sales, const Money.pesos(175));
      expect(s.collected, Money.zero);
      expect(s.writtenOff, const Money.pesos(175));
      expect(s.outstanding, Money.zero);
      expect(stampsEarned(off), 0);
    });
  });

  group('delivery apps', () {
    const app = DeliveryApp(name: 'Foodpanda', markup: 2550, commission: 3000);

    test('prices go up to the whole peso, add-ons too', () {
      expect(app.priceOf(const Money.pesos(175)), const Money.pesos(220));
      expect(app.priceOf(Money.zero), Money.zero);
      expect(
        app.method.estimatedFee(const Money.pesos(100)),
        const Money.pesos(30),
      );
    });

    test('an order changes to app prices and back exactly', () {
      final menu = MenuCatalog(
        categories: const [
          MenuCategory(
            id: 'coffee',
            name: 'Coffee',
            station: Station.bar,
            items: [_latte],
          ),
        ],
        modifierGroups: const {
          'milk': ModifierGroup(id: 'milk', name: 'Milk', modifiers: [_oat]),
        },
      );
      final line = _line(_latte, n: 2, mods: [_oat]);
      final dearer = repriced(line, app.onMenu(menu));
      expect(dearer.total, const Money.pesos((220 + 63) * 2));
      expect(repriced(dearer, menu).total, line.total);
      expect(repriced(_line(_cookie), menu).total, const Money.pesos(250));
    });

    test('settings survive being saved', () {
      const s = CafeSettings(deliveryApps: [app], stampsNeeded: 5);
      final back = CafeSettings.fromMap(s.toMap());
      expect(back.deliveryApps.single.markup, 2550);
      expect(back.stampsNeeded, 5);
    });
  });

  test('the shelf is the last category, sold out when none are left', () {
    ShelfItem item(ShelfKind kind, {int sold = 0}) => ShelfItem(
      id: kind.name,
      kind: kind,
      name: kind.label,
      price: const Money.pesos(450),
      count: 3,
      sold: sold,
      lent: kind == ShelfKind.book ? 1 : 0,
    );
    final menu = withShelf(
      MenuCatalog(categories: const [], modifierGroups: const {}),
      [item(ShelfKind.beans, sold: 3), item(ShelfKind.book)],
    );
    expect(menu.categories.last.name, 'Beans & books');
    expect([for (final i in menu.items) i.canSell], [false, true]);
    final o = _order('o', [_line(item(ShelfKind.book).menuItem)]);
    expect(o.needsMaking, isFalse);
    expect(stampsEarned(_paid(o)), 0);
  });

  group('hours', () {
    Shift shift(
      DateTime from,
      DateTime? to, [
      List<ShiftBreak> breaks = const [],
    ]) => Shift(id: 's', staffId: 'a', start: from, end: to, breaks: breaks);
    final now = DateTime(2026, 12, 12, 12);

    test('a night shift over midnight', () {
      final s = shift(DateTime(2026, 12, 11, 17), DateTime(2026, 12, 12, 3));
      expect(s.worked(now), const Duration(hours: 10));
      expect(s.night(now), const Duration(hours: 5));
      expect(s.overtime(now), const Duration(hours: 2));
    });

    test('an early shift has the end of the night in it', () {
      final s = shift(DateTime(2026, 12, 12, 4), DateTime(2026, 12, 12, 9));
      expect(s.night(now), const Duration(hours: 2));
    });

    test('long breaks come off, short ones are paid', () {
      final s = shift(DateTime(2026, 12, 11, 20), DateTime(2026, 12, 12, 2), [
        (
          start: DateTime(2026, 12, 11, 21, 30),
          end: DateTime(2026, 12, 11, 22, 30),
        ),
        (start: DateTime(2026, 12, 12, 0), end: DateTime(2026, 12, 12, 0, 20)),
      ]);
      expect(s.worked(now), const Duration(hours: 5));
      expect(s.night(now), const Duration(hours: 3, minutes: 30));
    });

    test('still working, and forgotten', () {
      final s = shift(DateTime(2026, 12, 11, 17), null);
      expect(s.worked(DateTime(2026, 12, 11, 19)), const Duration(hours: 2));
      expect(s.looksForgotten(DateTime(2026, 12, 12, 1)), isFalse);
      expect(s.looksForgotten(DateTime(2026, 12, 12, 10)), isTrue);
      expect(hoursText(const Duration(minutes: 450)), '7 h 30 min');
    });
  });
}

const _card = ManualDiscountKind.stampCard;
