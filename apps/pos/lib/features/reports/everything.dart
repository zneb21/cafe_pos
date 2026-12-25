import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_data/nahum_data.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../common/format.dart';
import '../../data/providers.dart';
import '../staff/staff_providers.dart';
import 'report_csv.dart';

/// Every record from [from] to [to] as spreadsheets in one zip, for the
/// bookkeeper or for moving elsewhere. Customers' names, phone numbers and
/// IDs are left out.
Future<Uint8List> everythingZip(
  WidgetRef ref,
  DateTime from,
  DateTime to,
) async {
  final db = ref.read(databaseProvider);
  final staff = {
    for (final s in await ref.read(allStaffProvider.future)) s.id: s.name,
  };
  return recordsZip(db, from, to, staffNames: staff);
}

Future<Uint8List> recordsZip(
  PosDatabase db,
  DateTime from,
  DateTime to, {
  Map<String, String> staffNames = const {},
}) async {
  final start = db.businessDay.startOf(from);
  final end = db.businessDay.endOf(to);
  final orders = await db.ordersBetween(from, to);
  final booklet = await db.receiptNumbersBetween(from, to);
  final numbers = {for (final o in orders) o.id: o.number};
  String who(String? id) => id == null ? '' : staffNames[id] ?? 'Former staff';
  String at(DateTime t) => '${fileDate(t)} ${formatTime(t)}';
  final day = db.businessDay.dateOf;

  final files = <String, List<List<Object?>>>{
    'orders.csv': [
      [
        'Business day', 'Order', 'Made', 'Type', 'Staff', //
        'Menu prices', 'Total', 'VAT included', 'Paid', 'Still owed',
        'Voided because', 'Booklet number',
      ],
      for (final o in orders)
        [
          fileDate(day(o.createdAt)),
          o.number,
          at(o.createdAt),
          o.typeLabel,
          who(o.staffId),
          csvAmount(o.subtotal),
          csvAmount(o.total),
          csvAmount(o.bill.vatAmount),
          csvAmount(o.paid),
          csvAmount(o.balance),
          o.voidReason,
          booklet[o.id],
        ],
    ],
    'items.csv': [
      [
        'Business day', 'Order', 'Voided', 'Item', 'Size', 'Changes', //
        'Quantity', 'Menu price', 'After discounts', 'Ingredients',
      ],
      for (final o in orders)
        for (final l in o.lines)
          [
            fileDate(day(o.createdAt)),
            o.number,
            o.isVoided ? 'yes' : '',
            l.item.name,
            l.variant.name,
            l.modifiers.map((m) => m.name).join('; '),
            l.quantity,
            csvAmount(l.total),
            csvAmount(o.netOf(l)),
            if (l.cost case final c?) csvAmount(c) else '',
          ],
    ],
    'payments.csv': [
      ['Order', 'Voided', 'Paid', 'By', 'Amount', 'Reference', 'Checked'],
      for (final o in orders)
        for (final p in o.payments)
          [
            o.number,
            o.isVoided ? 'yes' : '',
            at(p.at),
            p.method.name,
            csvAmount(p.amount),
            p.reference,
            p.verified ? 'yes' : '',
          ],
    ],
    'refunds.csv': [
      ['Order', 'Given back', 'By', 'Amount', 'Reason'],
      for (final r in await db.refundsBetween(start, end))
        [
          numbers[r.orderId] ?? (await db.order(r.orderId))?.number,
          at(r.at),
          r.method.name,
          csvAmount(r.amount),
          r.reason,
        ],
    ],
    'expenses.csv': [
      ['When', 'Kind', 'For', 'Amount', 'From the drawer', 'Staff'],
      for (final e in (await db.expensesBetween(start, end)).reversed)
        [
          at(e.at),
          e.category.label,
          e.description,
          csvAmount(e.amount),
          e.fromDrawer ? 'yes' : '',
          who(e.staffId),
        ],
    ],
    'drawer.csv': [
      ['When', 'What', 'Amount', 'Reason'],
      for (final m in await db.cashMovementsBetween(start, end))
        [
          at(m.at),
          switch (m.kind) {
            CashMovementKind.cashIn => 'Cash in',
            CashMovementKind.payOut => 'Paid out',
            CashMovementKind.safeDrop => 'Moved to the safe',
          },
          csvAmount(m.amount),
          m.reason,
        ],
    ],
    'held-for-later.csv': [
      ['When', 'What', 'By', 'Amount', 'Reference'],
      for (final m in await db.heldMovesBetween(start, end))
        [
          at(m.at),
          (await db.heldAccount(m.heldId))?.kind.label,
          m.method.name,
          csvAmount(m.amount),
          m.reference,
        ],
    ],
    'days.csv': [
      ['Business day', 'Starting cash', 'Counted', 'Should have been', 'Note'],
      for (final d in await db.daysBetween(from, to))
        [
          d.date,
          csvAmount(Money(d.float)),
          if (d.countedCash case final c?) csvAmount(Money(c)) else '',
          csvAmount(
            (await db.moneySummary(DateTime.parse(d.date))).cash.expected,
          ),
          d.closingNote,
        ],
    ],
  };

  // Writing and packing a year of rows would freeze the screen.
  return compute(_pack, {
    for (final MapEntry(:key, :value) in files.entries)
      key: [
        for (final row in value) [for (final c in row) c],
      ],
  });
}

Uint8List _pack(Map<String, List<List<Object?>>> files) {
  final zip = Archive();
  for (final MapEntry(:key, :value) in files.entries) {
    // The mark at the start tells Excel the file is UTF-8.
    final bytes = utf8.encode('\uFEFF${value.map(csvRow).join('\r\n')}\r\n');
    zip.addFile(ArchiveFile.bytes(key, bytes));
  }
  return ZipEncoder().encodeBytes(zip);
}
