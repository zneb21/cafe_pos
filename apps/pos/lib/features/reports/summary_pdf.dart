import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../common/format.dart';
import '../../data/file_access.dart';
import '../../data/providers.dart';
import '../register/menu_provider.dart';
import '../settings/settings_providers.dart';
import 'report_providers.dart';
import 'reports_screen.dart';

/// Saves the summary of [from] to [to]. A single day also shows its cash
/// count. False if the owner cancelled.
Future<bool> saveSummaryPdf(
  WidgetRef ref,
  DateTime from,
  DateTime to, {
  SalesReport? report,
}) async {
  final db = ref.read(databaseProvider);
  final r = report ?? await db.report(from, to);
  final oneDay = from == to;
  final day = oneDay ? await db.day(from) : null;
  final files = ref.read(fileAccessProvider);
  final settings = await ref.read(cafeSettingsProvider.future);
  final before = comparisonFor(from, to, DateTime(9999))!;
  final bytes = await summaryPdf(
    r,
    from: from,
    to: to,
    cafe: settings.name,
    address: settings.address,
    printedAt: ref.read(clockProvider)(),
    categoryNames: categoryNames(await ref.read(menuProvider.future)),
    cash: oneDay ? (await db.moneySummary(from)).cash : null,
    counted: day?.countedCash == null ? null : Money(day!.countedCash!),
    note: day?.closingNote,
    insights: oneDay
        ? const []
        : insightsFor(r, await db.report(before.was, before.until)),
  );
  final name = oneDay ? fileDate(from) : '${fileDate(from)}-to-${fileDate(to)}';
  return files.save(
    'cafe-nahum-summary-$name.pdf',
    bytes,
    mimeType: 'application/pdf',
  );
}

/// The summary as a page or two of A4.
Future<Uint8List> summaryPdf(
  SalesReport r, {
  required DateTime from,
  required DateTime to,
  required String cafe,
  required String address,
  required DateTime printedAt,
  Map<String, String> categoryNames = const {},
  CashOnHand? cash,
  Money? counted,
  String? note,
  List<Insight> insights = const [],
}) async {
  Future<pw.Font> font(String name) async =>
      pw.Font.ttf(await rootBundle.load('packages/nahum_ui/fonts/$name.ttf'));
  final plain = await font('Poppins-Regular');
  final bold = await font('Poppins-SemiBold');
  // Poppins has no peso sign.
  final peso = await font('NahumPeso-Regular');
  const ink = PdfColor.fromInt(0xFF3B2414);
  const rust = PdfColor.fromInt(0xFF8A330A);
  const line = PdfColor.fromInt(0xFFDCC9A8);
  final body = pw.TextStyle(font: plain, fontSize: 10, color: ink);
  final strong = body.copyWith(font: bold);

  pw.Widget row(String label, String value, {bool total = false}) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(child: pw.Text(label, style: total ? strong : body)),
        pw.SizedBox(width: 8),
        pw.Text(value, style: total ? strong : body),
      ],
    ),
  );
  pw.Widget card(String title, List<pw.Widget> rows) => pw.Container(
    width: 250,
    padding: const pw.EdgeInsets.only(bottom: 14),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Text(title, style: strong.copyWith(fontSize: 12, color: rust)),
        pw.Divider(color: line, height: 6, thickness: 0.8),
        ...rows,
      ],
    ),
  );
  List<MapEntry<K, Money>> largest<K>(Map<K, Money> m) =>
      m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  String signed(Money m) => m.isZero
      ? 'Exactly right'
      : m.isNegative
      ? 'Short ${(-m).format()}'
      : 'Over ${m.format()}';

  final oneDay = from == to;
  final other = r.expensesTotal - r.stockBought;
  final cards = [
    card('Sales', [
      row('Menu prices', r.grossSales.format()),
      for (final e in r.discounts.entries)
        row('Less ${e.key} discount', '-${e.value.format()}'),
      row('Sales', r.sales.format(), total: true),
      if (!r.refunded.isZero) ...[
        row('Less refunds', '-${r.refunded.format()}'),
        row('Net sales', r.netSales.format(), total: true),
      ],
      if (!r.vatAmount.isZero)
        row('VAT included in sales', r.vatAmount.format()),
      row('Orders', '${r.orderCount}'),
      row('Average order', r.averageTicket.format()),
      if (r.voidCount > 0)
        row('Voided, not in sales (${r.voidCount})', r.voided.format()),
    ]),
    if (r.byMethod.isNotEmpty || !r.unpaid.isZero)
      card('How these orders were paid', [
        for (final e in largest(r.byMethod)) row(e.key, e.value.format()),
        if (!r.unpaid.isZero) row('Still unpaid', r.unpaid.format()),
      ]),
    if (cash != null)
      card('Cash in the drawer', [
        row('Should be there', cash.expected.format()),
        if (counted != null) ...[
          row('Counted', counted.format()),
          row('Result', signed(cash.difference(counted)), total: true),
        ] else
          row('Counted', 'Not closed yet'),
        if (note != null && note.isNotEmpty)
          pw.Text('Note: $note', style: body),
      ]),
    if (r.items.isNotEmpty)
      card('Best sellers', [
        for (final i in r.topItems.take(10))
          row('${i.quantity} x ${i.name}', i.sales.format()),
      ]),
    if (r.byCategory.isNotEmpty)
      card('By category', [
        for (final e in largest(r.byCategory))
          row(categoryNames[e.key] ?? e.key, e.value.format()),
      ]),
    if (!r.expensesTotal.isZero)
      card('Expenses', [
        for (final e in largest(r.expensesByCategory))
          row(e.key.label, e.value.format()),
        row('Total', r.expensesTotal.format(), total: true),
      ]),
    if (r.hasCosts)
      card('Profit, estimated', [
        row('Net sales', r.netSales.format()),
        if (!r.vatOnNetSales.isZero)
          row('Less VAT', '-${r.vatOnNetSales.format()}'),
        row('Less ingredients used', '-${r.costOfGoods.format()}'),
        if (!r.wasted.isZero) row('Less thrown away', '-${r.wasted.format()}'),
        if (!r.writtenOff.isZero)
          row('Less orders given up on', '-${r.writtenOff.format()}'),
        if (!other.isZero) row('Less other expenses', '-${other.format()}'),
        row('Left over', r.estimatedProfit.format(), total: true),
        if (!r.salesWithoutCost.isZero)
          pw.Text(
            'Too high: ${r.salesWithoutCost.format()} of sales have no '
            'ingredient cost yet.',
            style: body.copyWith(fontSize: 9),
          ),
      ]),
  ];

  final doc = pw.Document(
    title: '$cafe summary',
    author: cafe,
    theme: pw.ThemeData.withFont(base: plain, bold: bold, fontFallback: [peso]),
  );
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      footer: (c) => pw.Text(
        'Made ${formatDay(printedAt)}, ${formatTime(printedAt)}. '
        'For the cafe\'s own records, not an official receipt or tax report. '
        'Page ${c.pageNumber} of ${c.pagesCount}',
        style: body.copyWith(fontSize: 8),
      ),
      build: (_) => [
        pw.Text(cafe, style: strong.copyWith(fontSize: 22, color: rust)),
        if (address.isNotEmpty) pw.Text(address, style: body),
        pw.SizedBox(height: 6),
        pw.Text(
          oneDay
              ? '${formatDay(from)}, ${from.year}'
              : '${formatDay(from)}, ${from.year} to '
                    '${formatDay(to)}, ${to.year}',
          style: strong.copyWith(fontSize: 14),
        ),
        pw.SizedBox(height: 14),
        if (insights.isNotEmpty) ...[
          for (final i in insights)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.RichText(
                text: pw.TextSpan(
                  text: '${i.text} ',
                  style: strong,
                  children: [pw.TextSpan(text: i.basis, style: body)],
                ),
              ),
            ),
          pw.SizedBox(height: 10),
        ],
        pw.Wrap(spacing: 15, children: cards),
      ],
    ),
  );
  return doc.save();
}
