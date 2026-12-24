import 'package:nahum_domain/nahum_domain.dart';

import '../../common/format.dart';

String _cell(Object? v) {
  final s = '${v ?? ''}';
  return s.contains(RegExp(r'[",\n]')) ? '"${s.replaceAll('"', '""')}"' : s;
}

String _row(List<Object?> cells) => cells.map(_cell).join(',');

/// Plain amounts with two decimals, so spreadsheets read them as numbers.
String _amt(Money m) => (m.centavos / 100).toStringAsFixed(2);

String _date(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// The report as one spreadsheet, section by section.
String reportCsv(
  SalesReport r, {
  required DateTime from,
  required DateTime to,
  Map<String, String> categoryNames = const {},
  Map<String, String> staffNames = const {},
}) {
  final out = <String>[
    _row(['Café Nahum sales report', _date(from), _date(to)]),
    '',
    _row(['Summary', 'Amount']),
    _row(['Sales', _amt(r.sales)]),
    _row(['Orders', r.orderCount]),
    _row(['Average order', _amt(r.averageTicket)]),
    _row(['Menu prices before discounts', _amt(r.grossSales)]),
    _row(['VAT included', _amt(r.vatAmount)]),
    _row(['Refunds', _amt(r.refunded)]),
    _row(['Net sales', _amt(r.netSales)]),
    _row(['Expenses', _amt(r.expensesTotal)]),
    if (!r.writtenOff.isZero)
      _row(['Unpaid orders given up on', _amt(r.writtenOff)]),
    _row(['Net sales less expenses', _amt(r.profitBeforeCostOfGoods)]),
    if (r.hasCosts) ...[
      _row(['Ingredients used', _amt(r.costOfGoods)]),
      _row(['Thrown away', _amt(r.wasted)]),
      _row(['Expenses that bought stock', _amt(r.stockBought)]),
      _row(['Sales with no cost yet', _amt(r.salesWithoutCost)]),
      _row(['Estimated profit', _amt(r.estimatedProfit)]),
    ],
    _row(['Still unpaid', _amt(r.unpaid)]),
    _row(['Voided orders', r.voidCount]),
    _row(['Voided amount', _amt(r.voided)]),
    '',
    _row([
      'Item',
      'Quantity',
      'Sales',
      if (r.hasCosts) ...[
        'Sold with a known cost',
        'Their sales without VAT',
        'Their ingredients',
        'Left over',
      ],
    ]),
    for (final i in r.topItems)
      _row([
        i.name,
        i.quantity,
        _amt(i.sales),
        if (r.hasCosts) ...[
          i.costedQuantity,
          _amt(i.costedSales),
          _amt(i.cost),
          _amt(i.margin),
        ],
      ]),
    '',
    _row(['Category', 'Sales']),
    for (final e in r.byCategory.entries)
      _row([categoryNames[e.key] ?? e.key, _amt(e.value)]),
    '',
    _row(['Paid by', 'Amount']),
    for (final e in r.byMethod.entries) _row([e.key, _amt(e.value)]),
    '',
    _row(['Discount', 'Amount']),
    for (final e in r.discounts.entries) _row([e.key, _amt(e.value)]),
    '',
    _row(['Staff', 'Orders', 'Sales']),
    for (final e in r.byStaff.entries)
      _row([staffNames[e.key] ?? e.key, e.value.orders, _amt(e.value.sales)]),
    '',
    _row(['Expense', 'Amount']),
    for (final e in r.expensesByCategory.entries)
      _row([e.key.label, _amt(e.value)]),
  ];
  return '${out.join('\r\n')}\r\n';
}

/// The senior citizen / PWD sales list the bookkeeper files.
String statutoryCsv(SalesReport r) {
  final out = <String>[
    _row([
      'Date',
      'Time',
      'Order',
      'Type',
      'ID number',
      'Name',
      'VAT-exempt sales',
      'Discount',
    ]),
    for (final s in r.statutorySales)
      _row([
        _date(s.at),
        formatTime(s.at),
        s.orderNumber,
        s.type.code,
        s.idNumber,
        s.name,
        _amt(s.vatExemptSales),
        _amt(s.discount),
      ]),
  ];
  return '${out.join('\r\n')}\r\n';
}
