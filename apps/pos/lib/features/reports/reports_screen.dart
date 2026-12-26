import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../data/file_access.dart';
import '../register/menu_provider.dart';
import '../staff/staff_providers.dart';
import '../story/story_screen.dart';
import 'everything.dart';
import 'heat_map.dart';
import 'report_csv.dart';
import 'summary_pdf.dart';
import 'report_providers.dart';
import '../../common/problem.dart';
import '../../common/range_bar.dart';
import '../../data/problem_log.dart';

/// Sales, the menu mix, discounts and spending for any stretch of days,
/// worked out on this device from the café's own records.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(reportProvider);
    final range = ref.watch(reportRangeProvider);
    return NahumPage(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          if (report.value != null)
            Padding(
              padding: const EdgeInsets.only(right: NahumSpace.sm),
              child: _SaveMenu(report: report.value!, range: range),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RangeBar(provider: reportRangeProvider),
          Expanded(
            child: report.when(
              skipLoadingOnRefresh: true,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => LoadProblem(
                'Could not work out the report.',
                error: e,
                stack: s,
                onRetry: () => ref.invalidate(reportProvider),
              ),
              data: (r) => _ReportBody(report: r, range: range),
            ),
          ),
        ],
      ),
    );
  }
}

/// The three ways to save these days: a page to read, a spreadsheet of the
/// totals, or every record behind them.
class _SaveMenu extends ConsumerWidget {
  const _SaveMenu({required this.report, required this.range});

  final SalesReport report;
  final ReportRange range;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MenuAnchor(
    menuChildren: [
      for (final (icon, label, run) in [
        (Icons.picture_as_pdf_outlined, 'Summary (PDF)', _pdf),
        (Icons.table_chart_outlined, 'Totals (spreadsheet)', _totals),
        (Icons.folder_zip_outlined, 'Every record (zip)', _all),
      ])
        MenuItemButton(
          leadingIcon: Icon(icon),
          onPressed: () => _run(context, ref, run),
          child: Text(label),
        ),
    ],
    builder: (context, menu, _) => BarAction(
      onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      icon: Icons.download_outlined,
      label: 'Save',
    ),
  );

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<bool> Function(WidgetRef) save,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    void say(String words) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(words)));
    try {
      if (await save(ref)) say('Saved.');
    } catch (e, s) {
      ProblemLog.add(e, s);
      say('Not saved. Try again.');
    }
  }

  String get _dates => '${fileDate(range.from)}-to-${fileDate(range.to)}';

  Future<bool> _pdf(WidgetRef ref) =>
      saveSummaryPdf(ref, range.from, range.to, report: report);

  Future<bool> _all(WidgetRef ref) async {
    final zip = await everythingZip(ref, range.from, range.to);
    return ref
        .read(fileAccessProvider)
        .save(
          'cafe-nahum-records-$_dates.zip',
          zip,
          mimeType: 'application/zip',
        );
  }

  Future<bool> _totals(WidgetRef ref) async {
    final r = report;
    final menu = ref.read(menuProvider).value;
    final staff = ref.read(allStaffProvider).value ?? const [];
    final csv = reportCsv(
      r,
      from: range.from,
      to: range.to,
      categoryNames: categoryNames(menu),
      staffNames: {for (final s in staff) s.id: s.name},
    );
    return ref
        .read(fileAccessProvider)
        .save(
          'cafe-nahum-sales-$_dates.csv',
          Uint8List.fromList(utf8.encode(csv)),
          mimeType: 'text/csv',
        );
  }
}

/// The names of the menu's categories, and of what is sold beside it.
Map<String, String> categoryNames(MenuCatalog? menu) => {
  for (final c in menu?.categories ?? const <MenuCategory>[]) c.id: c.name,
  ShelfItem.categoryId: 'Beans & books',
  CakeOrder.categoryId: 'Custom cakes',
};

class _ReportBody extends ConsumerWidget {
  const _ReportBody({required this.report, required this.range});

  final SalesReport report;
  final ReportRange range;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = report;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    if (r.orderCount == 0 && r.voidCount == 0 && r.expensesTotal.isZero) {
      return Center(
        child: Text(
          'No sales or expenses in these days.',
          style: text.bodyLarge!.copyWith(color: scheme.onSurfaceVariant),
        ),
      );
    }
    final menu = ref.watch(menuProvider).value;
    final staff = ref.watch(allStaffProvider).value ?? const [];
    final categoryName = categoryNames(menu);
    final staffName = {for (final s in staff) s.id: s.name};
    final multiDay = range.from != range.to;

    final sections = <Widget>[
      _Headline(report: r),
      const _WorthKnowing(),
      if (r.weekdaysOpen.length >= 5)
        _Card(
          title: 'When people come',
          child: HeatMap(report: r),
        ),
      if (r.byHour.isNotEmpty)
        _Card(
          title: 'Busiest hours',
          child: _Bars(
            entries: [
              for (final h in hoursInOrder(r.byHour.keys))
                (label: hourName(h), value: r.byHour[h]!),
            ],
          ),
        ),
      if (multiDay && r.byDay.length > 1)
        _Card(
          title: 'By day',
          child: _Bars(
            entries: [
              for (final d in r.byDay.keys.toList()..sort())
                (label: formatDay(d), value: r.byDay[d]!),
            ],
          ),
        ),
      if (r.items.isNotEmpty)
        _Card(
          title: 'Best sellers',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, item) in r.topItems.take(10).indexed)
                _Row(
                  '${i + 1}.  ${item.name}',
                  '${item.quantity} sold',
                  item.sales.format(),
                ),
              if (r.items.length > 10)
                _Note('and ${r.items.length - 10} more on the spreadsheet'),
            ],
          ),
        ),
      if (r.byCategory.isNotEmpty)
        _Card(
          title: 'By category',
          child: _Bars(
            entries: [
              for (final e
                  in r.byCategory.entries.toList()
                    ..sort((a, b) => b.value.compareTo(a.value)))
                (label: categoryName[e.key] ?? e.key, value: e.value),
            ],
          ),
        ),
      if (r.byMethod.isNotEmpty)
        _Card(
          title: 'How customers paid',
          child: Column(
            children: [
              for (final e
                  in r.byMethod.entries.toList()
                    ..sort((a, b) => b.value.compareTo(a.value)))
                _Row(e.key, _share(e.value, r.sales), e.value.format()),
              if (!r.unpaid.isZero) _Row('Still unpaid', '', r.unpaid.format()),
            ],
          ),
        ),
      if (r.addOns.isNotEmpty)
        _Card(
          title: 'Add-ons',
          child: Column(
            children: [
              for (final e
                  in (r.addOns.entries.toList()
                        ..sort((a, b) => b.value.compareTo(a.value)))
                      .take(8))
                _Row(
                  e.key,
                  r.barItems == 0
                      ? ''
                      : '${(e.value * 100 / r.barItems).round()}% of drinks',
                  '${e.value}×',
                ),
            ],
          ),
        ),
      if (r.discounts.isNotEmpty || r.voidCount > 0 || !r.refunded.isZero)
        _Card(
          title: 'Discounts, voids and refunds',
          child: Column(
            children: [
              for (final e in r.discounts.entries)
                _Row('${e.key} discount', '', e.value.format()),
              if (r.voidCount > 0)
                _Row(
                  'Voided',
                  '${r.voidCount} order${r.voidCount == 1 ? '' : 's'}',
                  r.voided.format(),
                ),
              if (!r.refunded.isZero) _Row('Refunded', '', r.refunded.format()),
              if (r.statutorySales.isNotEmpty) ...[
                const SizedBox(height: NahumSpace.sm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => _saveStatutory(context, ref),
                    icon: const Icon(Icons.badge_outlined),
                    label: Text(
                      'Save the senior/PWD list  ·  '
                      '${r.statutorySales.length}',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      if (r.byStaff.isNotEmpty)
        _Card(
          title: 'Staff',
          child: Column(
            children: [
              for (final e
                  in r.byStaff.entries.toList()
                    ..sort((a, b) => b.value.sales.compareTo(a.value.sales)))
                _Row(
                  staffName[e.key] ?? 'Former staff',
                  '${e.value.orders} order${e.value.orders == 1 ? '' : 's'}',
                  e.value.sales.format(),
                ),
            ],
          ),
        ),
      if (r.hasCosts) _Card(title: 'Profit, estimated', child: _Profit(r)),
      if (menuPlaces(r.items.values) case final places when places.isNotEmpty)
        _Card(title: 'What the menu earns', child: _MenuPlaces(places)),
      if (!r.expensesTotal.isZero)
        _Card(
          title: 'Expenses',
          child: Column(
            children: [
              for (final e
                  in r.expensesByCategory.entries.toList()
                    ..sort((a, b) => b.value.compareTo(a.value)))
                _Row(e.key.label, '', e.value.format()),
              // With costs, the profit card does this sum properly.
              if (!r.hasCosts) ...[
                const Divider(),
                _Row('Net sales', '', r.netSales.format()),
                _Row('Less expenses', '', '− ${r.expensesTotal.format()}'),
                if (!r.writtenOff.isZero)
                  _Row(
                    'Less unpaid orders given up on',
                    '',
                    '− ${r.writtenOff.format()}',
                  ),
                _Row(
                  'Left over',
                  'before the cost of ingredients',
                  r.profitBeforeCostOfGoods.format(),
                  strong: true,
                ),
              ],
            ],
          ),
        ),
    ];

    return LayoutBuilder(
      builder: (context, box) {
        final columns = box.maxWidth >= 1000 ? 2 : 1;
        final width = columns == 1
            ? box.maxWidth - NahumSpace.md * 2
            : (box.maxWidth - NahumSpace.md * 3) / 2;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            NahumSpace.md,
            0,
            NahumSpace.md,
            NahumSpace.xl,
          ),
          child: Wrap(
            spacing: NahumSpace.md,
            runSpacing: NahumSpace.md,
            children: [
              for (final (i, s) in sections.indexed)
                SizedBox(
                  // The headline and what stands out span the full width.
                  width: i < 2 ? box.maxWidth - NahumSpace.md * 2 : width,
                  child: s,
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveStatutory(BuildContext context, WidgetRef ref) async {
    final saved = await ref
        .read(fileAccessProvider)
        .save(
          'cafe-nahum-senior-pwd-${fileDate(range.from)}-to-${fileDate(range.to)}.csv',
          Uint8List.fromList(utf8.encode(statutoryCsv(report))),
          mimeType: 'text/csv',
        );
    if (saved && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Senior/PWD list saved.')));
    }
  }
}

/// What stands out in these days, and the way to the story page.
class _WorthKnowing extends ConsumerWidget {
  const _WorthKnowing();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final worth = ref.watch(insightsProvider).value;
    final d = worth?.dates;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (worth != null && worth.found.isNotEmpty) ...[
          _Card(
            title: 'Worth knowing',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final i in worth.found) InsightLine(i),
                _Note(
                  '${formatDay(d!.from)} to ${formatDay(d.to)}, compared with '
                  '${formatDay(d.was)} to ${formatDay(d.until)}.',
                ),
              ],
            ),
          ),
          const SizedBox(height: NahumSpace.sm),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const StoryScreen()),
            ),
            icon: const Icon(Icons.auto_stories_outlined),
            label: Text('Read it as a story', style: text.labelLarge),
          ),
        ),
      ],
    );
  }
}

/// Hours from the 5 AM start of the business day, so late nights come last.
List<int> hoursInOrder(Iterable<int> hours) =>
    hours.toList()..sort((a, b) => ((a - 5) % 24).compareTo((b - 5) % 24));

String _share(Money part, Money whole) =>
    whole.isZero ? '' : '${(part.centavos * 100 / whole.centavos).round()}%';

class _Headline extends StatelessWidget {
  const _Headline({required this.report});

  final SalesReport report;

  @override
  Widget build(BuildContext context) {
    final r = report;
    final tiles = [
      ('Sales', r.sales.format()),
      ('Orders', '${r.orderCount}'),
      ('Average order', r.averageTicket.format()),
      ('Net after refunds', r.netSales.format()),
    ];
    return Wrap(
      spacing: NahumSpace.md,
      runSpacing: NahumSpace.md,
      children: [
        for (final (label, value) in tiles)
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 160),
            child: _Stat(label: label, value: value),
          ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(NahumSpace.md),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.all(NahumRadius.card),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: text.labelLarge!.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: NahumSpace.xs),
          Text(value, style: text.headlineSmall!.tabular),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(NahumSpace.md),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.all(NahumRadius.card),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: NahumSpace.sm),
          child,
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.detail, this.value, {this.strong = false});

  final String label;
  final String detail;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final style = strong ? text.titleMedium! : text.bodyLarge!;
    final more = Text(
      detail,
      style: text.bodyMedium!.copyWith(color: scheme.onSurfaceVariant),
    );
    // Large letters leave no room beside the name.
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NahumSpace.xs),
      child: Row(
        children: [
          Expanded(
            child: large
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: style),
                      if (detail.isNotEmpty) more,
                    ],
                  )
                : Text(label, style: style, overflow: TextOverflow.ellipsis),
          ),
          if (detail.isNotEmpty && !large)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: NahumSpace.sm),
              child: more,
            ),
          Text(value, style: style.tabular),
        ],
      ),
    );
  }
}

/// From sales down to what is left, one step a line.
class _Profit extends StatelessWidget {
  const _Profit(this.r);

  final SalesReport r;

  @override
  Widget build(BuildContext context) {
    final other = r.expensesTotal - r.stockBought;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Row('Net sales', '', r.netSales.format()),
        if (!r.vatOnNetSales.isZero)
          _Row('Less VAT', '', '− ${r.vatOnNetSales.format()}'),
        _Row('Less ingredients used', '', '− ${r.costOfGoods.format()}'),
        if (!r.wasted.isZero)
          _Row('Less thrown away', '', '− ${r.wasted.format()}'),
        if (!r.writtenOff.isZero)
          _Row(
            'Less unpaid orders given up on',
            '',
            '− ${r.writtenOff.format()}',
          ),
        if (!other.isZero)
          _Row('Less other expenses', '', '− ${other.format()}'),
        const Divider(),
        _Row('Left over', '', r.estimatedProfit.format(), strong: true),
        if (!r.salesWithoutCost.isZero)
          _Note(
            'Too high: ${r.salesWithoutCost.format()} of these sales have no '
            'recipe or price yet, so their ingredients are not taken off.',
          ),
        if (!r.stockBought.isZero)
          _Note(
            'Deliveries of ${r.stockBought.format()} count as they are used, '
            'not when they are paid.',
          ),
      ],
    );
  }
}

/// Items by how much they sell and earn, with what to do about it.
class _MenuPlaces extends StatelessWidget {
  const _MenuPlaces(this.places);

  final Map<MenuPlace, List<ItemSales>> places;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final place in MenuPlace.values)
          if (places[place] case final items?) ...[
            Padding(
              padding: const EdgeInsets.only(top: NahumSpace.sm),
              child: Text(place.label, style: text.titleMedium),
            ),
            _Note(place.advice),
            for (final i in items.take(5))
              _Row(
                i.name,
                '${i.costedQuantity} sold',
                '${i.marginEach.format()} each',
              ),
            if (items.length > 5)
              _Note('and ${items.length - 5} more on the spreadsheet'),
          ],
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: NahumSpace.xs),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

/// One series of amounts as thin horizontal bars, each labelled with its
/// value. A single colour: the bar length carries the meaning.
class _Bars extends StatelessWidget {
  const _Bars({required this.entries});

  final List<({String label, Money value})> entries;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final top = entries
        .map((e) => e.value.centavos)
        .fold(0, (a, b) => a > b ? a : b);
    return Column(
      children: [
        for (final e in entries)
          Tooltip(
            message: '${e.label}: ${e.value.format()}',
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(
                    width: 132,
                    child: Text(e.label, style: text.bodyMedium),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) => Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          height: 14,
                          width: top == 0
                              ? 0
                              : (box.maxWidth * e.value.centavos / top).clamp(
                                  2,
                                  box.maxWidth,
                                ),
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: const BorderRadius.horizontal(
                              right: Radius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 132,
                    child: Text(
                      e.value.format(),
                      textAlign: TextAlign.right,
                      style: text.bodyMedium!.tabular,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
