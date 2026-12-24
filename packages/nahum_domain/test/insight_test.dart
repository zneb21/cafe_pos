import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

const _latte = MenuItem(
  id: 'latte',
  name: 'Latte',
  categoryId: 'coffee',
  variants: [Variant(id: 'r', name: 'Regular', price: Money.pesos(100))],
);
const _tea = MenuItem(
  id: 'tea',
  name: 'Tea',
  categoryId: 'coffee',
  variants: [Variant(id: 'r', name: 'Regular', price: Money.pesos(50))],
);
var _n = 0;

Order _order(DateTime at, {int lattes = 0, int teas = 0, String? customer}) {
  _n++;
  return Order(
    id: 'o$_n',
    number: _n,
    createdAt: at,
    customerId: customer,
    customerName: customer,
    lines: [
      if (lattes > 0)
        OrderLine(
          item: _latte,
          variant: _latte.variants.first,
          quantity: lattes,
        ),
      if (teas > 0)
        OrderLine(item: _tea, variant: _tea.variants.first, quantity: teas),
    ],
  );
}

SalesReport _report(DateTime from, DateTime to, List<Order> orders) {
  const day = BusinessDay();
  return SalesReport.compute(
    start: day.startOf(from),
    end: day.endOf(to),
    orders: orders,
  );
}

void main() {
  // Two weeks from Monday 30 November 2026.
  DateTime d(int day, [int hour = 20]) => DateTime(2026, 11, 30 + day, hour);

  SalesReport week(
    int first, {
    required int lattes,
    int teas = 1,
    int each = 10,
  }) => _report(d(first, 0), d(first + 6, 0), [
    for (var i = 0; i < 7; i++)
      for (var k = 0; k < each; k++)
        _order(d(first + i, 14 + k % 8), lattes: lattes, teas: teas),
  ]);

  group('insights', () {
    test('stay silent without enough to go on', () {
      final few = _report(d(0, 0), d(5, 0), [
        for (var i = 0; i < 6; i++)
          for (var k = 0; k < 20; k++) _order(d(i), lattes: 1),
      ]);
      expect(insightsFor(few, few), isEmpty);
      final quiet = week(0, lattes: 1, each: 5);
      expect(insightsFor(quiet, quiet), isEmpty);
    });

    test('compare each day open, and show both numbers', () {
      final before = week(0, lattes: 1);
      final now = week(7, lattes: 2);
      final found = insightsFor(now, before);
      // 10 orders a day: 150 each before, 250 each now.
      expect(found.first.text, 'Sales are up 67% for each day open.');
      expect(
        found.first.basis,
        '₱2,500.00 a day over 7 days open, ₱1,500.00 over 7 days before',
      );
      expect(found.map((i) => i.text), contains('Latte is selling faster.'));
      expect(
        found.firstWhere((i) => i.text.startsWith('Latte')).basis,
        '140 sold in 7 days open, 70 in 7 days before',
      );
      expect(
        insightsFor(before, now).map((i) => i.text),
        contains('Latte is slowing down.'),
      );
    });

    test('a longer month is not a better one', () {
      final short = week(0, lattes: 1);
      final long = _report(d(0, 0), d(13, 0), [
        for (var i = 0; i < 14; i++)
          for (var k = 0; k < 10; k++)
            _order(d(i, 14 + k % 8), lattes: 1, teas: 1),
      ]);
      expect(
        insightsFor(long, short).first.text,
        'Sales are about the same as before.',
      );
    });

    test('the busiest hour and the strongest weekday', () {
      final r = _report(d(0, 0), d(13, 0), [
        for (var i = 0; i < 14; i++) ...[
          for (var k = 0; k < 4; k++) _order(d(i, 14 + k), lattes: 1),
          // Fridays bring four more at 9 PM.
          if (i % 7 == 4)
            for (var k = 0; k < 4; k++) _order(d(i, 21), lattes: 1),
        ],
      ]);
      final words = insightsFor(r, SalesReport.between(d(0), d(0)));
      expect(
        words.map((i) => i.text),
        contains('Friday is the strongest day.'),
      );
      expect(
        words.firstWhere((i) => i.text.startsWith('Friday')).basis,
        '₱800.00 each on average, over 2 of them. Most days: ₱400.00',
      );
    });

    test('1 AM belongs to the night before', () {
      final r = _report(d(4, 0), d(4, 0), [_order(d(5, 1), lattes: 1)]);
      expect(r.byWeekHour, {
        (weekday: DateTime.friday, hour: 1): const Money.pesos(100),
      });
    });
  });

  test('hours are said the way people say them', () {
    expect(hourSpan(20), '8 to 9 PM');
    expect(hourSpan(11), '11 AM to 12 PM');
    expect(hourSpan(23), '11 PM to 12 AM');
  });

  group('the story of a day', () {
    test('only says what happened', () {
      final orders = [
        _order(d(4, 15), teas: 1),
        for (var k = 0; k < 10; k++)
          _order(d(4, 20), lattes: 1, customer: k < 2 ? 'c$k' : null),
      ];
      final r = _report(d(4, 0), d(4, 0), orders);
      final story = Story.ofDay(
        r,
        orders,
        earlier: const [Money.pesos(500), Money.pesos(500), Money.pesos(500)],
      );
      expect(story.lines.map((l) => l.text), [
        'The day began with a Tea.',
        'Latte was the favourite.',
        'It was busiest from 8 to 9 PM.',
        '2 regulars came by.',
        'A better Friday than usual.',
      ]);
      expect(story.lines.last.basis, '₱1,050.00, usually ₱500.00');
    });

    test('an empty day has no story, and two weeks are not usual', () {
      final r = _report(d(4, 0), d(4, 0), const []);
      expect(Story.ofDay(r, const []).lines, isEmpty);
      expect(
        Story.ofDay(r, const [], earlier: const [Money.zero, Money.zero]).usual,
        isNull,
      );
    });
  });

  group('counting the drawer', () {
    test('adds up and keeps small money for change', () {
      final pieces = {
        const Money.pesos(1000): 3,
        const Money.pesos(500): 1,
        const Money.pesos(100): 8,
        const Money.pesos(20): 10,
        const Money(25): 4,
      };
      expect(piecesTotal(pieces), const Money.pesos(4501));
      final safe = piecesForSafe(pieces, const Money.pesos(1000));
      // Spare is 3,501: three thousands and the five hundred.
      expect(safe, {const Money.pesos(1000): 3, const Money.pesos(500): 1});
      expect(
        piecesTotal(pieces) - piecesTotal(safe),
        greaterThanOrEqualTo(const Money.pesos(1000)),
      );
    });

    test('nothing goes to the safe from a small drawer', () {
      expect(
        piecesForSafe({const Money.pesos(1000): 1}, const Money.pesos(800)),
        isEmpty,
      );
      expect(
        piecesForSafe({const Money.pesos(100): 3}, const Money.pesos(800)),
        isEmpty,
      );
    });
  });
}
