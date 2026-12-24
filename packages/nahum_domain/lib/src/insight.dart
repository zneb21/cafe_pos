import 'money.dart';
import 'order.dart';
import 'report.dart';

/// One plain sentence about how the café is doing, always with the
/// numbers it came from.
final class Insight {
  const Insight(this.text, this.basis);

  final String text;

  /// The numbers behind [text], which are also in Reports.
  final String basis;
}

const weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// "8 PM"
String hourName(int hour) {
  final h = hour % 12 == 0 ? 12 : hour % 12;
  return '$h ${hour % 24 < 12 ? 'AM' : 'PM'}';
}

/// "8 to 9 PM", "11 AM to 12 PM"
String hourSpan(int hour) {
  final end = (hour + 1) % 24;
  final same = (hour < 12) == (end < 12);
  return same
      ? '${hourName(hour).split(' ').first} to ${hourName(end)}'
      : '${hourName(hour)} to ${hourName(end)}';
}

String _days(int n) => n == 1 ? '1 day' : '$n days';

/// What is worth knowing about [now], compared with [before]. Says nothing
/// until there is enough to go on: a quiet week proves little.
List<Insight> insightsFor(
  SalesReport now,
  SalesReport before, {
  int leastDays = 7,
  int leastOrders = 50,
}) {
  final days = now.byDay.length;
  final daysBefore = before.byDay.length;
  if (days < leastDays || now.orderCount < leastOrders) return const [];
  final found = <Insight>[];
  final canCompare =
      daysBefore >= leastDays && before.orderCount >= leastOrders;

  if (canCompare && before.sales > Money.zero) {
    // Per day open, so a longer month does not look like a better one.
    final each = now.sales.scale(1, days);
    final was = before.sales.scale(1, daysBefore);
    final change =
        was.isZero
            ? 0
            : ((each.centavos - was.centavos) * 100 / was.centavos).round();
    final numbers =
        '${each.format()} a day over ${_days(days)} open, '
        '${was.format()} over ${_days(daysBefore)} before';
    found.add(
      Insight(switch (change) {
        >= 5 => 'Sales are up $change% for each day open.',
        <= -5 => 'Sales are down ${-change}% for each day open.',
        _ => 'Sales are about the same as before.',
      }, numbers),
    );
  }

  if (now.byHour.isNotEmpty) {
    final top = now.byHour.entries.reduce((a, b) => b.value > a.value ? b : a);
    final share = (top.value.centavos * 100 / now.sales.centavos).round();
    if (share >= 12) {
      found.add(
        Insight(
          'The busiest hour is ${hourSpan(top.key)}.',
          '${top.value.format()} of ${now.sales.format()}, $share%',
        ),
      );
    }
  }

  if (now.bestWeekday case final best?) {
    found.add(
      Insight(
        '${weekdayNames[best.weekday - 1]} is the strongest day.',
        '${best.each.format()} each on average, '
            'over ${best.days} of them. Most days: ${best.others.format()}',
      ),
    );
  }

  if (canCompare) {
    ItemSales? rising, falling;
    var up = 0.0, down = 0.0;
    double rate(ItemSales? i, int d) => (i?.quantity ?? 0) / d;
    for (final i in now.items.values.followedBy(
      before.items.values.where((i) => !now.items.containsKey(i.itemId)),
    )) {
      final sold = now.items[i.itemId]?.quantity ?? 0;
      final was = before.items[i.itemId]?.quantity ?? 0;
      // Something new did not rise, and something removed did not fall.
      if (sold == 0 || was == 0 || sold + was < 20) continue;
      final a = rate(now.items[i.itemId], days);
      final b = rate(before.items[i.itemId], daysBefore);
      if (a >= b * 1.3 && a - b > up) {
        up = a - b;
        rising = i;
      }
      if (a <= b * 0.7 && b - a > down) {
        down = b - a;
        falling = i;
      }
    }
    String numbers(ItemSales i) =>
        '${now.items[i.itemId]!.quantity} sold in ${_days(days)} open, '
        '${before.items[i.itemId]!.quantity} in ${_days(daysBefore)} before';
    if (rising != null) {
      found.add(Insight('${rising.name} is selling faster.', numbers(rising)));
    }
    if (falling != null) {
      found.add(Insight('${falling.name} is slowing down.', numbers(falling)));
    }
  }

  if (now.barItems >= 100 && now.addOns.isNotEmpty) {
    final top = now.addOns.entries.reduce((a, b) => b.value > a.value ? b : a);
    final share = (top.value * 100 / now.barItems).round();
    if (share >= 10) {
      found.add(
        Insight(
          '${top.key} is the most asked-for change to a drink.',
          '${top.value} times on ${now.barItems} drinks, $share%',
        ),
      );
    }
  }
  return found;
}

/// One day or month told as a few facts, for the story page.
final class Story {
  const Story({required this.lines, this.usual});

  final List<Insight> lines;

  /// An average earlier day of the same weekday, when there are enough.
  final Money? usual;

  /// Today's story. [orders] are the day's; [earlier] are sales on the same
  /// weekday in the weeks before, only days that were open.
  factory Story.ofDay(
    SalesReport day,
    List<Order> orders, {
    List<Money> earlier = const [],
  }) {
    final sold = [
      for (final o in orders)
        if (!o.isVoided) o,
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final usual =
        earlier.length < 3 ? null : Money.sum(earlier).scale(1, earlier.length);
    if (sold.isEmpty) return Story(lines: const [], usual: usual);
    final lines = <Insight>[];
    final first = sold.first;
    lines.add(
      Insight(
        'The day began with ${_aThing(first.lines.first.item.name)}.',
        'Order #${first.number}',
      ),
    );
    final top = day.topItems.first;
    if (top.quantity >= 3) {
      lines.add(
        Insight('${top.name} was the favourite.', '${top.quantity} sold'),
      );
    }
    if (sold.length >= 10) {
      final hour = day.byHour.entries.reduce(
        (a, b) => b.value > a.value ? b : a,
      );
      lines.add(
        Insight(
          'It was busiest from ${hourSpan(hour.key)}.',
          hour.value.format(),
        ),
      );
    }
    final regulars =
        {
          for (final o in sold)
            if (o.customerId != null) o.customerId,
        }.length;
    if (regulars > 0) {
      lines.add(
        Insight(
          regulars == 1 ? 'A regular came by.' : '$regulars regulars came by.',
          'Orders with a saved name',
        ),
      );
    }
    if (usual != null && !usual.isZero) {
      final change =
          ((day.sales.centavos - usual.centavos) * 100 / usual.centavos)
              .round();
      final name = weekdayNames[day.start.weekday - 1];
      lines.add(
        Insight(switch (change) {
          >= 10 => 'A better $name than usual.',
          <= -10 => 'A quieter $name than usual.',
          _ => 'A usual $name.',
        }, '${day.sales.format()}, usually ${usual.format()}'),
      );
    }
    return Story(lines: lines, usual: usual);
  }

  /// A month's story, compared with the month before.
  factory Story.ofMonth(SalesReport month, SalesReport before) {
    final lines = <Insight>[];
    if (month.byDay.isNotEmpty && month.byDay.length >= 3) {
      final best = month.byDay.entries.reduce(
        (a, b) => b.value > a.value ? b : a,
      );
      lines.add(
        Insight(
          'The best day was ${weekdayNames[best.key.weekday - 1]} '
          'the ${_nth(best.key.day)}.',
          best.value.format(),
        ),
      );
    }
    if (month.items.isNotEmpty) {
      final top = month.topItems.first;
      if (top.quantity >= 10) {
        lines.add(
          Insight('${top.name} was the favourite.', '${top.quantity} sold'),
        );
      }
    }
    return Story(lines: [...lines, ...insightsFor(month, before)]);
  }
}

String _aThing(String name) =>
    '${'AEIOU'.contains(name[0].toUpperCase()) ? 'an' : 'a'} $name';

String _nth(int n) => switch (n % 100) {
  11 || 12 || 13 => '${n}th',
  _ => switch (n % 10) {
    1 => '${n}st',
    2 => '${n}nd',
    3 => '${n}rd',
    _ => '${n}th',
  },
};
