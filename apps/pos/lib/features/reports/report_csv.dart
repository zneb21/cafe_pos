import 'package:nahum_domain/nahum_domain.dart';

import '../../common/format.dart';

String _cell(Object? v) {
  var s = '${v ?? ''}';
  // Typed words that a spreadsheet would run as a formula stay words.
  if (v is String &&
      s.startsWith(RegExp('[=+@-]')) &&
      num.tryParse(s) == null) {
    s = "'$s";
  }
  return s.contains(RegExp(r'[",\n]')) ? '"${s.replaceAll('"', '""')}"' : s;
}

String csvRow(List<Object?> cells) => cells.map(_cell).join(',');

/// Plain amounts with two decimals, so spreadsheets read them as numbers.
String csvAmount(Money m) => (m.centavos / 100).toStringAsFixed(2);

/// The report as one spreadsheet, section by section.
String reportCsv(
  SalesReport r, {
  required DateTime from,
  required DateTime to,
  Map<String, String> categoryNames = const {},
  Map<String, String> staffNames = const {},
}) {
  final out = <String>[
    csvRow(['Café Nahum sales report', fileDate(from), fileDate(to)]),
    '',
    csvRow(['Summary', 'Amount']),
    csvRow(['Sales', csvAmount(r.sales)]),
    csvRow(['Orders', r.orderCount]),
    csvRow(['Average order', csvAmount(r.averageTicket)]),
    csvRow(['Menu prices before discounts', csvAmount(r.grossSales)]),
    csvRow(['VAT included', csvAmount(r.vatAmount)]),
    csvRow(['Refunds', csvAmount(r.refunded)]),
    csvRow(['Net sales', csvAmount(r.netSales)]),
    csvRow(['Expenses', csvAmount(r.expensesTotal)]),
    if (!r.writtenOff.isZero)
      csvRow(['Unpaid orders given up on', csvAmount(r.writtenOff)]),
    csvRow(['Net sales less expenses', csvAmount(r.profitBeforeCostOfGoods)]),
    if (r.hasCosts) ...[
      csvRow(['Ingredients used', csvAmount(r.costOfGoods)]),
      csvRow(['Thrown away', csvAmount(r.wasted)]),
      csvRow(['Expenses that bought stock', csvAmount(r.stockBought)]),
      csvRow(['Sales with no cost yet', csvAmount(r.salesWithoutCost)]),
      csvRow(['Estimated profit', csvAmount(r.estimatedProfit)]),
    ],
    csvRow(['Still unpaid', csvAmount(r.unpaid)]),
    csvRow(['Voided orders', r.voidCount]),
    csvRow(['Voided amount', csvAmount(r.voided)]),
    '',
    csvRow([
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
      csvRow([
        i.name,
        i.quantity,
        csvAmount(i.sales),
        if (r.hasCosts) ...[
          i.costedQuantity,
          csvAmount(i.costedSales),
          csvAmount(i.cost),
          csvAmount(i.margin),
        ],
      ]),
    '',
    csvRow(['Category', 'Sales']),
    for (final e in r.byCategory.entries)
      csvRow([categoryNames[e.key] ?? e.key, csvAmount(e.value)]),
    '',
    csvRow(['Paid by', 'Amount']),
    for (final e in r.byMethod.entries) csvRow([e.key, csvAmount(e.value)]),
    '',
    csvRow(['Discount', 'Amount']),
    for (final e in r.discounts.entries) csvRow([e.key, csvAmount(e.value)]),
    '',
    csvRow(['Staff', 'Orders', 'Sales']),
    for (final e in r.byStaff.entries)
      csvRow([
        staffNames[e.key] ?? e.key,
        e.value.orders,
        csvAmount(e.value.sales),
      ]),
    '',
    csvRow(['Expense', 'Amount']),
    for (final e in r.expensesByCategory.entries)
      csvRow([e.key.label, csvAmount(e.value)]),
  ];
  return '${out.join('\r\n')}\r\n';
}

/// The senior citizen / PWD sales list the bookkeeper files.
String statutoryCsv(SalesReport r) {
  final out = <String>[
    csvRow([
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
      csvRow([
        fileDate(s.at),
        formatTime(s.at),
        s.orderNumber,
        s.type.code,
        s.idNumber,
        s.name,
        csvAmount(s.vatExemptSales),
        csvAmount(s.discount),
      ]),
  ];
  return '${out.join('\r\n')}\r\n';
}
