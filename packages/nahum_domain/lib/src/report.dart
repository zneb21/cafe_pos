import 'business_day.dart';
import 'discount.dart';
import 'expense.dart';
import 'menu.dart';
import 'money.dart';
import 'order.dart';
import 'refund.dart';
import 'tax.dart';

/// How one menu item sold.
final class ItemSales {
  ItemSales(this.itemId, this.name, this.categoryId);

  final String itemId;
  final String name;
  final String categoryId;
  int quantity = 0;
  Money sales = Money.zero;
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
  SalesReport._();

  late final DateTime start;
  late final DateTime end;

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

  /// Net sales less expenses. Cost of goods comes with stock (Phase 4).
  Money get profitBeforeCostOfGoods => netSales - expensesTotal;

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
    BusinessDay businessDay = const BusinessDay(),
  }) {
    bool inRange(DateTime t) => !t.isBefore(start) && t.isBefore(end);
    final r =
        SalesReport._()
          ..start = start
          ..end = end;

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
      if (o.staffId != null) {
        final s = r.byStaff[o.staffId!];
        r.byStaff[o.staffId!] = (
          orders: (s?.orders ?? 0) + 1,
          sales: (s?.sales ?? Money.zero) + o.total,
        );
      }

      // Item sales are shared out after the discount, so they add up to
      // the order's total.
      Money ratio(Money m) =>
          o.subtotal.isZero
              ? Money.zero
              : m.scale(o.total.centavos, o.subtotal.centavos);
      for (final l in o.lines) {
        final it = r.items.putIfAbsent(
          l.item.id,
          () => ItemSales(l.item.id, l.item.name, l.item.categoryId),
        );
        it.quantity += l.quantity;
        it.sales += ratio(l.total);
        r.byCategory[l.item.categoryId] =
            (r.byCategory[l.item.categoryId] ?? Money.zero) + ratio(l.total);
        if (l.item.station == Station.bar) r.barItems += l.quantity;
        for (final m in l.modifiers) {
          r.addOns[m.name] = (r.addOns[m.name] ?? 0) + l.quantity;
        }
      }

      switch (o.discount) {
        case final StatutoryDiscount d:
          final off = bill.specialDiscount;
          final code = {for (final h in d.holders) h.type.code}.join(' + ');
          r.discounts[code] = (r.discounts[code] ?? Money.zero) + off;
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
            r.statutorySales.add(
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
          r.discounts[d.kind.label] =
              (r.discounts[d.kind.label] ?? Money.zero) + bill.otherDiscount;
        case null:
          break;
      }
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
    for (final e in expenses.where((e) => inRange(e.at))) {
      r.expensesTotal += e.amount;
      r.expensesByCategory[e.category] =
          (r.expensesByCategory[e.category] ?? Money.zero) + e.amount;
    }
    return r;
  }
}
