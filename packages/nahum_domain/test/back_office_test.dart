import 'dart:convert';

import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

const oat = Modifier(id: 'oat', name: 'Oat milk', price: Money.pesos(50));
const milk = ModifierGroup(id: 'milk', name: 'Milk', modifiers: [oat]);
const latteV = Variant(id: 'i16', name: 'Iced 16oz', price: Money.pesos(175));
const latte = MenuItem(
  id: 'latte',
  name: 'Nahum Latte',
  categoryId: 'coffee',
  variants: [latteV],
  modifierGroupIds: ['milk'],
);
const pastaV = Variant(id: 'one', name: 'Regular', price: Money.pesos(220));
const pasta = MenuItem(
  id: 'pasta',
  name: 'Carbonara',
  categoryId: 'pasta',
  station: Station.kitchen,
  variants: [pastaV],
);
const biscuit = MenuItem(
  id: 'biscoff',
  name: 'Biscoff biscuit',
  categoryId: 'coffee',
  variants: [Variant(id: 'one', name: 'One', price: Money.pesos(25))],
);

MenuCatalog menu() => MenuCatalog(
  categories: const [
    MenuCategory(
      id: 'coffee',
      name: 'Coffee',
      station: Station.bar,
      items: [latte, biscuit],
    ),
    MenuCategory(
      id: 'pasta',
      name: 'Pasta',
      station: Station.kitchen,
      items: [pasta],
    ),
  ],
  modifierGroups: const {'milk': milk},
);

DateTime at(int day, int hour, [int minute = 0]) =>
    DateTime(2026, 12, day, hour, minute);

void main() {
  group('editing the menu', () {
    test('saves and reads back exactly, sold out and suggestions included', () {
      final m = menu()
          .withSoldOut('pasta', true)
          .withItem(latte.copyWith(upsellItemId: () => 'biscoff'));
      final json = jsonEncode(m.toJson());
      final back = MenuCatalog.fromJson(
        jsonDecode(json) as Map<String, Object?>,
      );
      expect(jsonEncode(back.toJson()), json);
      expect(back.item('pasta')!.soldOut, isTrue);
      expect(back.item('pasta')!.canSell, isFalse);
      expect(back.item('latte')!.upsellItemId, 'biscoff');
    });

    test('an item is replaced in place, or moved with its new category', () {
      var m = menu().withItem(
        latte.copyWith(
          name: 'Nahum Latte (new)',
          variants: const [
            Variant(id: 'i16', name: 'Iced 16oz', price: Money.pesos(185)),
          ],
        ),
      );
      expect(m.category('coffee')!.items.first.name, 'Nahum Latte (new)');
      expect(m.item('latte')!.variants.single.price, const Money.pesos(185));

      m = m.withItem(m.item('biscoff')!.copyWith(categoryId: 'pasta'));
      expect(m.category('coffee')!.items.map((i) => i.id), ['latte']);
      expect(m.category('pasta')!.items.map((i) => i.id), ['pasta', 'biscoff']);
      // It is now made where its new category is made.
      expect(m.item('biscoff')!.station, Station.kitchen);

      expect(
        () => m.withItem(pasta.copyWith(categoryId: 'nowhere')),
        throwsArgumentError,
      );
    });

    test('changing a category\'s station moves its items with it', () {
      final m = menu().withCategory(
        menu().category('pasta')!.copyWith(station: Station.pastry),
      );
      expect(m.item('pasta')!.station, Station.pastry);
    });

    test('removing an item stops others suggesting it', () {
      final m = menu()
          .withItem(latte.copyWith(upsellItemId: () => 'biscoff'))
          .withoutItem('biscoff');
      expect(m.item('biscoff'), isNull);
      expect(m.item('latte')!.upsellItemId, isNull);
    });

    test('a suggestion must be a real item', () {
      expect(
        () => menu().withItem(latte.copyWith(upsellItemId: () => 'ghost')),
        throwsFormatException,
      );
    });

    test('categories move and only an empty one can be removed', () {
      final m = menu().moveCategory('pasta', -1);
      expect(m.categories.map((c) => c.id), ['pasta', 'coffee']);
      expect(m.moveCategory('pasta', -1), same(m));
      expect(() => m.withoutCategory('pasta'), throwsStateError);
      final empty = m.withoutItem('pasta').withoutCategory('pasta');
      expect(empty.categories.map((c) => c.id), ['coffee']);
    });

    test('a new day puts every sold-out item back on sale', () {
      final m =
          menu()
              .withSoldOut('pasta', true)
              .withSoldOut('latte', true)
              .withNothingSoldOut();
      expect(m.items.where((i) => i.soldOut), isEmpty);
      expect(() => menu().withSoldOut('ghost', true), throwsArgumentError);
    });

    test('an add-on group in use cannot be removed', () {
      expect(() => menu().withoutGroup('milk'), throwsStateError);
      final m = menu()
          .withItem(latte.copyWith(modifierGroupIds: const []))
          .withoutGroup('milk');
      expect(m.modifierGroups, isEmpty);
    });
  });

  group('expenses', () {
    test('need a description and an amount', () {
      Expense make(String d, Money a) => Expense(
        id: 'e',
        at: at(11, 9),
        category: ExpenseCategory.supplies,
        description: d,
        amount: a,
        fromDrawer: true,
      );
      expect(make('  Ice  ', const Money.pesos(80)).description, 'Ice');
      expect(() => make(' ', const Money.pesos(80)), throwsArgumentError);
      expect(() => make('Ice', Money.zero), throwsArgumentError);
    });

    test('cash from the drawer lowers the cash expected; others do not', () {
      final sale = Order(
        id: 'a',
        number: 1,
        createdAt: at(11, 10),
        lines: [OrderLine(item: pasta, variant: pastaV)],
      ).pay(
        paymentId: 'p',
        method: PaymentMethod.cash,
        tendered: const Money.pesos(220),
        at: at(11, 10),
      );
      final summary = MoneySummary.compute(
        start: at(11, 5),
        end: at(12, 5),
        float: const Money.pesos(1000),
        orders: [sale],
        expenses: [
          Expense(
            id: 'ice',
            at: at(11, 11),
            category: ExpenseCategory.ingredients,
            description: 'Ice',
            amount: const Money.pesos(100),
            fromDrawer: true,
          ),
          Expense(
            id: 'rent',
            at: at(11, 12),
            category: ExpenseCategory.rent,
            description: 'Rent',
            amount: const Money.pesos(5000),
            fromDrawer: false,
          ),
        ],
      );
      expect(summary.cash.payOuts, const Money.pesos(100));
      expect(summary.cash.expected, const Money.pesos(1000 + 220 - 100));
    });
  });

  test('café settings survive being saved and read back', () {
    const s = CafeSettings(
      name: 'Café Nahum',
      address: 'Jaro',
      tin: '123-456-789-00000',
      vatStatus: VatStatus.nonVat,
      setupDone: true,
    );
    final back = CafeSettings.fromMap(s.toMap());
    expect(back.tin, s.tin);
    expect(back.vatStatus, VatStatus.nonVat);
    expect(back.setupDone, isTrue);
    expect(CafeSettings.fromMap(const {}).setupDone, isFalse);
    expect(s.copyWith(tin: () => null).tin, isNull);
  });

  test('a non-VAT order keeps its status: 20% off, no VAT', () {
    final o = Order(
      id: 'n',
      number: 1,
      createdAt: at(11, 10),
      lines: [OrderLine(item: pasta, variant: pastaV)],
      vatStatus: VatStatus.nonVat,
    ).withDiscount(
      StatutoryDiscount(
        holders: [
          DiscountHolder(
            type: SpecialDiscountType.seniorCitizen,
            idNumber: 'SC-1',
            name: 'Lola',
          ),
        ],
      ),
    );
    expect(o.bill.vatAmount, Money.zero);
    expect(o.total, const Money.pesos(176));
    expect(o.withLines(o.lines).vatStatus, VatStatus.nonVat);
  });

  group('the sales report', () {
    final latteOat = OrderLine(
      item: latte,
      variant: latteV,
      modifiers: const [oat],
      quantity: 2,
    );
    final o1 = Order(
          id: 'o1',
          number: 1,
          createdAt: at(11, 10),
          lines: [latteOat],
          staffId: 'joy',
        )
        .pay(
          paymentId: 'p1',
          method: PaymentMethod.cash,
          tendered: const Money.pesos(450),
          at: at(11, 10),
        )
        .refund(
          method: PaymentMethod.cash,
          amount: const Money.pesos(50),
          at: at(11, 16),
          reason: 'Spilled',
        );
    final o2 = Order(
      id: 'o2',
      number: 2,
      createdAt: at(11, 14),
      lines: [
        OrderLine(item: pasta, variant: pastaV),
        OrderLine(item: latte, variant: latteV),
      ],
    ).withDiscount(
      ManualDiscount(
        kind: ManualDiscountKind.promo,
        reason: 'Opening week',
        percentBasisPoints: 1000,
      ),
    );
    final o2paid = o2.pay(
      paymentId: 'p2',
      method: PaymentMethod.gcash,
      tendered: o2.total,
      at: at(11, 14),
    );
    final o3 = Order(
          id: 'o3',
          number: 3,
          createdAt: at(11, 14, 30),
          lines: [OrderLine(item: pasta, variant: pastaV)],
        )
        .withDiscount(
          StatutoryDiscount(
            holders: [
              DiscountHolder(
                type: SpecialDiscountType.seniorCitizen,
                idNumber: 'SC-1',
                name: 'Lolo Ben',
              ),
              DiscountHolder(
                type: SpecialDiscountType.pwd,
                idNumber: 'PWD-2',
                name: 'Ana Cruz',
              ),
            ],
          ),
        )
        .savePayLater(PayLater.tab, customerName: 'Lolo Ben');
    final o4 = Order(
          id: 'o4',
          number: 4,
          createdAt: at(11, 15),
          lines: [OrderLine(item: latte, variant: latteV)],
        )
        .pay(
          paymentId: 'p4',
          method: PaymentMethod.cash,
          tendered: const Money.pesos(175),
          at: at(11, 15),
        )
        .voidWithRefunds('Wrong order', at: at(11, 15, 5));
    final nextDay = Order(
      id: 'o5',
      number: 1,
      createdAt: at(12, 6),
      lines: [OrderLine(item: pasta, variant: pastaV)],
    );
    Expense spent(String id, DateTime t, ExpenseCategory c, int pesos) =>
        Expense(
          id: id,
          at: t,
          category: c,
          description: id,
          amount: Money.pesos(pesos),
          fromDrawer: c != ExpenseCategory.rent,
        );

    final r = SalesReport.compute(
      start: at(11, 5),
      end: at(12, 5),
      orders: [o1, o2paid, o3, o4, nextDay],
      refunds: [...o1.refunds, ...o4.refunds],
      expenses: [
        spent('ice', at(11, 11), ExpenseCategory.ingredients, 100),
        spent('rent', at(11, 12), ExpenseCategory.rent, 500),
        spent('later', at(12, 6), ExpenseCategory.supplies, 80),
      ],
    );

    test('counts sales on their day and leaves voids out', () {
      expect(r.orderCount, 3);
      expect(o2.total, const Money(35550));
      expect(r.sales, const Money(45000) + o2.total + o3.total);
      expect(r.averageTicket, r.sales.scale(1, 3));
      expect(r.voidCount, 1);
      expect(r.voided, const Money.pesos(175));
      expect(r.unpaid, o3.total);
      expect(r.byStaff['joy'], (orders: 1, sales: const Money.pesos(450)));
    });

    test('a voided order\'s refund does not come off a second time', () {
      expect(r.refunded, const Money.pesos(50));
      expect(r.netSales, r.sales - const Money.pesos(50));
      expect(r.expensesTotal, const Money.pesos(600));
      expect(r.profitBeforeCostOfGoods, r.netSales - const Money.pesos(600));
      expect(
        r.expensesByCategory[ExpenseCategory.rent],
        const Money.pesos(500),
      );
    });

    test('items are shared out after discounts and add up to sales', () {
      final latteSales = r.items['latte']!;
      final pastaSales = r.items['pasta']!;
      expect(latteSales.quantity, 3);
      expect(pastaSales.quantity, 2);
      expect(latteSales.sales + pastaSales.sales, r.sales);
      expect(r.topItems.first.itemId, 'latte');
      expect(r.byCategory['coffee']! + r.byCategory['pasta']!, r.sales);
      expect(r.addOns, {'Oat milk': 2});
      expect(r.barItems, 3);
    });

    test('hours, payment mix and discounts', () {
      expect(r.byHour[10], const Money.pesos(450));
      expect(r.byHour[14], o2.total + o3.total);
      expect(r.byMethod, {'Cash': const Money.pesos(450), 'GCash': o2.total});
      expect(r.discounts['Promo'], const Money(3950));
      expect(r.discounts['SC + PWD'], o3.bill.specialDiscount);
    });

    test('the senior/PWD list shares one bill between its ID holders', () {
      expect(r.statutorySales.map((s) => s.idNumber), ['SC-1', 'PWD-2']);
      expect(
        r.statutorySales[0].discount + r.statutorySales[1].discount,
        o3.bill.specialDiscount,
      );
      expect(
        r.statutorySales[0].vatExemptSales + r.statutorySales[1].vatExemptSales,
        o3.bill.vatExemptSales,
      );
      expect(r.statutorySales.first.orderNumber, 3);
    });
  });
}
