import 'business_day.dart';
import 'discount.dart';
import 'expense.dart';
import 'menu.dart';
import 'money.dart';
import 'order.dart';
import 'payment.dart';
import 'refund.dart';
import 'stock.dart';
import 'tax.dart';

/// How one menu item sold.
final class ItemSales {
  ItemSales(this.itemId, this.name, this.categoryId);

  final String itemId;
  final String name;
  final String categoryId;
  int quantity = 0;
  Money sales = Money.zero;

  /// How many were sold with a known cost, what those brought in without
  /// VAT, and what they cost to make.
  int costedQuantity = 0;
  Money costedSales = Money.zero;
  Money cost = Money.zero;

  /// What is left of [costedSales] after ingredients.
  Money get margin => costedSales - cost;

  Money get marginEach =>
      costedQuantity == 0 ? Money.zero : margin.scale(1, costedQuantity);
}

/// How an item does on the menu, compared with the others.
enum MenuPlace {
  star('Stars', 'Sell well and earn well. Keep them the same.'),
  steady(
    'Busy but low-earning',
    'Sell well, earn little. Check the recipe or price.',
  ),
  hidden('Hidden gems', 'Earn well but sell little. Suggest them more.'),
  rethink('Think again', 'Sell little and earn little.');

  const MenuPlace(this.label, this.advice);
  final String label;
  final String advice;
}

/// Sorts [items] with a known cost by how much they sell and earn. Empty
/// until there is enough to compare. An item sells well at 70% of an even
/// share or more, the usual rule in menu engineering, and earns well at
/// the average margin or more.
Map<MenuPlace, List<ItemSales>> menuPlaces(
  Iterable<ItemSales> items, {
  int leastItems = 4,
  int leastSold = 50,
}) {
  final costed = [
    for (final i in items)
      if (i.costedQuantity > 0) i,
  ];
  final sold = costed.fold(0, (n, i) => n + i.costedQuantity);
  if (costed.length < leastItems || sold < leastSold) return const {};
  final margin = Money.sum(costed.map((i) => i.margin)).centavos;
  final places = <MenuPlace, List<ItemSales>>{};
  for (final i in costed..sort((a, b) => b.margin.compareTo(a.margin))) {
    // Whole numbers on both sides, so nothing depends on rounding.
    final popular = i.costedQuantity * costed.length * 10 >= sold * 7;
    final earns = i.margin.centavos * sold >= margin * i.costedQuantity;
    final place = switch ((popular, earns)) {
      (true, true) => MenuPlace.star,
      (true, false) => MenuPlace.steady,
      (false, true) => MenuPlace.hidden,
      (false, false) => MenuPlace.rethink,
    };
    places.putIfAbsent(place, () => []).add(i);
  }
  return places;
}

/// One senior/PWD (or other statutory) sale, for the bookkeeper's list.
final class StatutorySale {
  const StatutorySale({
    required this.at,
    required this.orderNumber,
    required this.type,
    required this.idNumber,
    required this.name,
    required this.vatExemptSales,
    required this.discount,
  });

  final DateTime at;
  final int orderNumber;
  final SpecialDiscountType type;
  final String idNumber;
  final String name;

  /// This holder's share of the VAT-exempt sales and of the 20% off.
  final Money vatExemptSales;
  final Money discount;
}

/// Sales, menu mix, discounts, voids, staff and expenses for a period.
/// Orders count on the day they were made; refunds and expenses on the
/// day they happened.
final class SalesReport {
  /// An empty report, to be filled from totals added up elsewhere.
  SalesReport.between(this.start, this.end);

  final DateTime start;
  final DateTime end;

  int orderCount = 0;
  Money sales = Money.zero;

  /// Menu prices before discounts.
  Money grossSales = Money.zero;
  Money vatAmount = Money.zero;

  int voidCount = 0;
  Money voided = Money.zero;
  Money refunded = Money.zero;
  Money expensesTotal = Money.zero;

  final Map<String, ItemSales> items = {};
  final Map<String, Money> byCategory = {};

  /// Hour of day (0–23) → sales.
  final Map<int, Money> byHour = {};

  /// Business day (its date at midnight) → sales. A sale at 2 AM counts
  /// on the day before, like the books.
  final Map<DateTime, Money> byDay = {};

  /// Business weekday (1 is Monday) and hour of day → sales. Saturday at
  /// 1 AM is still Friday night.
  final Map<({int weekday, int hour}), Money> byWeekHour = {};

  /// How many of each weekday had sales.
  Map<int, int> get weekdaysOpen {
    final n = <int, int>{};
    for (final d in byDay.keys) {
      n[d.weekday] = (n[d.weekday] ?? 0) + 1;
    }
    return n;
  }

  /// The weekday that sells the most on average, with how the other
  /// weekdays do. Null until it was open twice, with two others to compare,
  /// and only if it stands out by a tenth.
  ({int weekday, int days, Money each, Money others})? get bestWeekday {
    final open = weekdaysOpen;
    if (open.length < 3) return null;
    final total = <int, Money>{};
    for (final MapEntry(:key, :value) in byDay.entries) {
      total[key.weekday] = (total[key.weekday] ?? Money.zero) + value;
    }
    Money each(int d) => total[d]!.scale(1, open[d]!);
    final best = open.keys.reduce((a, b) => each(b) > each(a) ? b : a);
    final otherDays = byDay.length - open[best]!;
    final others = (sales - total[best]!).scale(1, otherDays);
    if (open[best]! < 2 || each(best).centavos * 10 < others.centavos * 11) {
      return null;
    }
    return (weekday: best, days: open[best]!, each: each(best), others: others);
  }

  void addWeekHour(DateTime day, int hour, Money amount) {
    final key = (weekday: day.weekday, hour: hour);
    byWeekHour[key] = (byWeekHour[key] ?? Money.zero) + amount;
  }

  /// Payment method name → amount paid, for this period's orders.
  final Map<String, Money> byMethod = {};

  /// Still owed on this period's orders (pay later).
  Money unpaid = Money.zero;

  /// Modifier name → how many items had it.
  final Map<String, int> addOns = {};

  /// Drinks made at the bar: the base for add-on rates.
  int barItems = 0;

  /// "SC", "PWD", "Promo"... → amount taken off.
  final Map<String, Money> discounts = {};
  final List<StatutorySale> statutorySales = [];

  /// Staff id → orders and sales.
  final Map<String, ({int orders, Money sales})> byStaff = {};
  final Map<ExpenseCategory, Money> expensesByCategory = {};

  Money get averageTicket =>
      orderCount == 0 ? Money.zero : sales.scale(1, orderCount);

  /// Sales less refunds.
  Money get netSales => sales - refunded;

  /// What the ingredients in this period's orders cost, where known.
  Money costOfGoods = Money.zero;

  /// Sales of items whose cost is not known yet.
  Money salesWithoutCost = Money.zero;

  /// What was thrown away, at cost.
  Money wasted = Money.zero;

  /// Expenses that paid for deliveries: a cost only once used.
  Money stockBought = Money.zero;

  /// Unpaid orders given up on in this period, whenever they were made.
  Money writtenOff = Money.zero;

  /// VAT on what was kept: money handed back carries its share of it.
  Money get vatOnNetSales =>
      sales.isZero
          ? Money.zero
          : vatAmount.scale(netSales.centavos, sales.centavos);

  bool get hasCosts => !costOfGoods.isZero;

  /// Net sales less VAT, ingredients used, waste and other expenses. Only
  /// as complete as the recipes: see [salesWithoutCost].
  Money get estimatedProfit =>
      netSales -
      vatOnNetSales -
      costOfGoods -
      wasted -
      writtenOff -
      (expensesTotal - stockBought);

  /// Net sales less expenses, before looking at ingredients.
  Money get profitBeforeCostOfGoods => netSales - expensesTotal - writtenOff;

  List<ItemSales> get topItems =>
      items.values.toList()..sort((a, b) {
        final q = b.quantity.compareTo(a.quantity);
        return q != 0 ? q : b.sales.compareTo(a.sales);
      });

  factory SalesReport.compute({
    required DateTime start,
    required DateTime end,
    required Iterable<Order> orders,
    Iterable<Refund> refunds = const [],
    Iterable<Expense> expenses = const [],
    Iterable<StockMovement> stock = const [],
    BusinessDay businessDay = const BusinessDay(),
  }) {
    bool inRange(DateTime t) => !t.isBefore(start) && t.isBefore(end);
    final r = SalesReport.between(start, end);

    for (final o in orders.where((o) => !o.isVoided)) {
      for (final p in o.payments.where((p) => inRange(p.at))) {
        if (p.method.kind == PaymentKind.writtenOff) r.writtenOff += p.amount;
      }
    }

    for (final o in orders.where((o) => inRange(o.createdAt))) {
      if (o.isVoided) {
        r.voidCount++;
        r.voided += o.total;
        continue;
      }
      final bill = o.bill;
      r.orderCount++;
      r.sales += o.total;
      r.grossSales += o.subtotal;
      r.vatAmount += bill.vatAmount;
      for (final p in o.payments) {
        r.byMethod[p.method.name] =
            (r.byMethod[p.method.name] ?? Money.zero) + p.amount;
      }
      r.unpaid += o.balance;
      final hour = o.createdAt.hour;
      r.byHour[hour] = (r.byHour[hour] ?? Money.zero) + o.total;
      final day = businessDay.dateOf(o.createdAt);
      r.byDay[day] = (r.byDay[day] ?? Money.zero) + o.total;
      r.addWeekHour(day, hour, o.total);
      if (o.staffId != null) {
        final s = r.byStaff[o.staffId!];
        r.byStaff[o.staffId!] = (
          orders: (s?.orders ?? 0) + 1,
          sales: (s?.sales ?? Money.zero) + o.total,
        );
      }

      for (final l in o.lines) {
        final it = r.items.putIfAbsent(
          l.item.id,
          () => ItemSales(l.item.id, l.item.name, l.item.categoryId),
        );
        it.quantity += l.quantity;
        it.sales += o.netOf(l);
        if (l.cost case final cost?) {
          it
            ..costedQuantity += l.quantity
            ..costedSales +=
                o.total.isZero
                    ? Money.zero
                    : o
                        .netOf(l)
                        .scale(
                          (o.total - bill.vatAmount).centavos,
                          o.total.centavos,
                        )
            ..cost += cost;
          r.costOfGoods += cost;
        } else {
          r.salesWithoutCost += o.netOf(l);
        }
        r.byCategory[l.item.categoryId] =
            (r.byCategory[l.item.categoryId] ?? Money.zero) + o.netOf(l);
        if (l.item.station == Station.bar) r.barItems += l.quantity;
        for (final m in l.modifiers) {
          r.addOns[m.name] = (r.addOns[m.name] ?? 0) + l.quantity;
        }
      }

      r.addDiscount(o);
    }

    // A voided order is already out of sales; its refunds must not come
    // off a second time.
    final voidedIds = {
      for (final o in orders)
        if (o.isVoided) o.id,
    };
    for (final f in refunds.where(
      (f) => inRange(f.at) && !voidedIds.contains(f.orderId),
    )) {
      r.refunded += f.amount;
    }
    expenses.where((e) => inRange(e.at)).forEach(r.addExpense);
    for (final m in stock.where((m) => inRange(m.at))) {
      if (m.kind == StockMovementKind.waste) r.wasted -= m.value;
    }
    return r;
  }

  /// Counts [o]'s discount, and the IDs behind it for the bookkeeper.
  void addDiscount(Order o) {
    final bill = o.bill;
    switch (o.discount) {
      case final StatutoryDiscount d:
        final off = bill.specialDiscount;
        final code = {for (final h in d.holders) h.type.code}.join(' + ');
        discounts[code] = (discounts[code] ?? Money.zero) + off;
        // Shared equally among the holders on the order; VAT-exempt sales
        // only among those who are VAT-exempt.
        final offShares = off.split(d.holders.length);
        final exempt = d.holders.where(d.isVatExempt).toList();
        final exemptShares =
            exempt.isEmpty
                ? const <Money>[]
                : bill.vatExemptSales.split(exempt.length);
        for (final (i, h) in d.holders.indexed) {
          final e = exempt.indexOf(h);
          statutorySales.add(
            StatutorySale(
              at: o.createdAt,
              orderNumber: o.number,
              type: h.type,
              idNumber: h.idNumber,
              name: h.name,
              vatExemptSales: e < 0 ? Money.zero : exemptShares[e],
              discount: offShares[i],
            ),
          );
        }
      case final ManualDiscount d:
        discounts[d.kind.label] =
            (discounts[d.kind.label] ?? Money.zero) + bill.otherDiscount;
      case null:
        break;
    }
  }

  void addExpense(Expense e) {
    expensesTotal += e.amount;
    if (e.forStock) stockBought += e.amount;
    expensesByCategory[e.category] =
        (expensesByCategory[e.category] ?? Money.zero) + e.amount;
  }
}
