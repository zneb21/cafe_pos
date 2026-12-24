import 'discount.dart';
import 'menu.dart';
import 'money.dart';
import 'order.dart';
import 'order_line.dart';

/// A regular who agreed to be kept in the café's list.
final class Customer {
  Customer({
    required this.id,
    required String name,
    required this.agreedAt,
    this.phone,
    this.allergies,
    this.note,
    this.birthday,
    this.canCharge = false,
    this.creditLimit,
  }) : name = name.trim() {
    if (this.name.isEmpty) throw ArgumentError('A name is required');
  }

  final String id;
  final String name;

  /// When they said yes to being kept here, as the Data Privacy Act asks.
  final DateTime agreedAt;
  final String? phone;

  /// Shown on every order they make.
  final String? allergies;
  final String? note;
  final Birthday? birthday;

  /// Trusted to pay on another day.
  final bool canCharge;

  /// The most they may owe. Null means no limit.
  final Money? creditLimit;

  /// Why [amount] more cannot go on their account, or null if it can.
  String? cannotCharge(Money amount, {required Money owed}) {
    if (!canCharge) return '$name has no account yet.';
    final limit = creditLimit;
    if (limit != null && owed + amount > limit) {
      return 'This would be over the ${limit.format()} limit: '
          '${owed.format()} is already owed.';
    }
    return null;
  }
}

/// A day of the year. No year is kept: the café has no need for an age.
final class Birthday {
  Birthday(this.month, this.day) {
    // 2000 was a leap year, so 29 February is a real day.
    final d = DateTime(2000, month, day);
    if (d.month != month || d.day != day) {
      throw ArgumentError('There is no day $day in month $month');
    }
  }

  factory Birthday.parse(String text) {
    final [m, d] = text.split('-');
    return Birthday(int.parse(m), int.parse(d));
  }

  final int month;
  final int day;

  /// Within three days of [date], either side of New Year too.
  bool isNear(DateTime date) {
    final on = DateTime.utc(date.year, date.month, date.day);
    return [-1, 0, 1].any((y) {
      final b = DateTime.utc(date.year + y, month, day);
      return b.difference(on).inDays.abs() <= 3;
    });
  }

  @override
  String toString() => '${'$month'.padLeft(2, '0')}-${'$day'.padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is Birthday && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(month, day);
}

/// A customer with what the café keeps count of.
final class CustomerCard {
  const CustomerCard({
    required this.customer,
    this.owed = Money.zero,
    this.stamps = 0,
    this.credit = Money.zero,
    this.visits = 0,
    this.lastVisit,
    this.lastTreat,
  });

  final Customer customer;

  /// Still to pay, on every unpaid order in their name.
  final Money owed;
  final int stamps;

  /// Store credit left to use.
  final Money credit;
  final int visits;
  final DateTime? lastVisit;

  /// When they last had a birthday treat.
  final DateTime? lastTreat;

  /// Whether a birthday treat can be given on [date]: near the day, and
  /// not already given for it.
  bool treatIsDue(DateTime date) =>
      (customer.birthday?.isNear(date) ?? false) &&
      (lastTreat == null || date.difference(lastTreat!).inDays > 180);
}

/// The one choice they order again and again: in at least two of the
/// [recent] orders (newest first), the most often. Null if there is none.
OrderLine? usualOf(Iterable<Order> recent) {
  final times = <String, int>{};
  final latest = <String, OrderLine>{};
  for (final o in recent.where((o) => !o.isVoided)) {
    for (final l in o.lines) {
      latest.putIfAbsent(l.choiceKey, () => l);
    }
    for (final key in {for (final l in o.lines) l.choiceKey}) {
      times[key] = (times[key] ?? 0) + 1;
    }
  }
  String? best;
  for (final MapEntry(:key, :value) in times.entries) {
    if (value >= 2 && (best == null || value > times[best]!)) best = key;
  }
  return best == null ? null : latest[best]!.copyWith(quantity: 1);
}

/// One free drink: the dearest on the order. Null when there is no drink.
ManualDiscount? freeDrink(List<OrderLine> lines, ManualDiscountKind kind) {
  Money? best;
  String? name;
  for (final l in lines.where((l) => l.item.station == Station.bar)) {
    if (best == null || l.unitPrice > best) {
      best = l.unitPrice;
      name = l.item.name;
    }
  }
  if (best == null || best.isZero) return null;
  return ManualDiscount(kind: kind, reason: 'Free $name', amount: best);
}

/// The stamps an order earns once it is paid: one for each drink, except
/// one that was free. An order written off earns none.
int stampsEarned(Order order) {
  if (order.isVoided || !order.isSettled || order.isWrittenOff) return 0;
  final drinks = order.lines
      .where((l) => l.item.station == Station.bar)
      .fold(0, (n, l) => n + l.quantity);
  final free = switch (order.discount) {
    ManualDiscount(:final kind) when kind.isFreeDrink => 1,
    _ => 0,
  };
  return drinks > free ? drinks - free : 0;
}

/// A polite reminder to copy into a message.
String reminderText({
  required String cafe,
  required String name,
  required Money owed,
  required List<String> days,
}) =>
    'Hi $name! This is $cafe. A gentle reminder that ${owed.format()} from '
    '${_and(days)} is still on your account. You can settle it any time you '
    'visit. Salamat!';

String _and(List<String> words) => switch (words) {
  [] => 'earlier',
  [final one] => one,
  _ => '${words.sublist(0, words.length - 1).join(', ')} and ${words.last}',
};
