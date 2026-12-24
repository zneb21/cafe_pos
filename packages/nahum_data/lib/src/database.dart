import 'dart:convert';
import 'dart:math' show min;

import 'package:drift/drift.dart';
import 'package:nahum_domain/nahum_domain.dart';

import 'tables.dart';

part 'activity.dart';
part 'backup.dart';
part 'cakes.dart';
part 'customers.dart';
part 'database.g.dart';
part 'days.dart';
part 'floor.dart';
part 'held.dart';
part 'money.dart';
part 'orders.dart';
part 'settings.dart';
part 'staff.dart';
part 'shelf.dart';
part 'shifts.dart';
part 'stock.dart';

/// The café's on-device database. Nothing here talks to a network.
@DriftDatabase(
  tables: [
    Orders,
    OrderLines,
    LineModifiers,
    Payments,
    PaymentPhotos,
    ReceiptNumbers,
    StaffMembers,
    OrderDiscounts,
    DiscountHolders,
    AuditLog,
    CafeTables,
    TableSessions,
    Settings,
    MenuDocuments,
    PaymentQrs,
    Expenses,
    CashMovements,
    Refunds,
    BusinessDays,
    AppState,
    Suppliers,
    Ingredients,
    RecipeLines,
    AddOnParts,
    StockMovements,
    Deliveries,
    Customers,
    Stamps,
    HeldAccounts,
    HeldMoves,
    Cakes,
    ShelfItems,
    BookLoans,
    Shifts,
    ShiftBreaks,
  ],
)
class PosDatabase extends _$PosDatabase {
  PosDatabase(super.executor, {this.businessDay = const BusinessDay()});

  final BusinessDay businessDay;

  static const currentSchema = 14;

  @override
  int get schemaVersion => currentSchema;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(paymentPhotos);
      if (from < 3) await m.createTable(receiptNumbers);
      if (from < 4) {
        await m.createTable(staffMembers);
        await m.addColumn(orders, orders.staffId);
      }
      if (from < 5) {
        await m.createTable(orderDiscounts);
        await m.createTable(discountHolders);
      }
      if (from < 6) {
        await m.addColumn(refunds, refunds.staffId);
        await m.createTable(auditLog);
      }
      if (from < 7) {
        await m.addColumn(orders, orders.prepStage);
        await m.addColumn(orders, orders.prepAt);
        // Orders from before the queue existed were made long ago.
        await customStatement("UPDATE orders SET prep_stage = 'done'");
      }
      if (from < 8) await m.addColumn(orders, orders.orderType);
      if (from < 9) {
        await m.addColumn(orders, orders.tableId);
        await m.createTable(cafeTables);
        await m.createTable(tableSessions);
      }
      if (from < 10) {
        await m.addColumn(orders, orders.vatStatus);
        await m.createTable(settings);
        await m.createTable(menuDocuments);
        await m.createTable(paymentQrs);
        await m.createTable(expenses);
      }
      if (from < 11) {
        // Databases older than 5 got the table above, already complete.
        if (from >= 5) {
          await m.addColumn(orderDiscounts, orderDiscounts.ruleVersion);
        }
        await m.createTable(appState);
      }
      if (from < 12) {
        await m.addColumn(orders, orders.gross);
        await m.addColumn(orders, orders.total);
        await m.addColumn(orders, orders.vat);
        await m.addColumn(orderLines, orderLines.net);
        for (final index in [
          ordersByDate,
          ordersByTime,
          ordersByTable,
          ordersPayLater,
          linesByOrder,
          modifiersByLine,
          paymentsByOrder,
          paymentsByTime,
          photosByPayment,
          receiptsByNumber,
          receiptsByTime,
          holdersByOrder,
          movementsByTime,
          refundsByOrder,
          refundsByTime,
          sessionsByTable,
          expensesByTime,
          logByTime,
        ]) {
          await m.createIndex(index);
        }
      }
      if (from < 13) {
        await m.addColumn(orderLines, orderLines.used);
        await m.addColumn(orderLines, orderLines.cost);
        for (final table in <TableInfo<Table, Object?>>[
          suppliers,
          ingredients,
          recipeLines,
          addOnParts,
          stockMovements,
          deliveries,
        ]) {
          await m.createTable(table);
        }
        await m.createIndex(stockByDate);
        await m.createIndex(stockByIngredient);
      }
      if (from < 14) {
        await m.addColumn(orders, orders.channel);
        for (final table in <TableInfo<Table, Object?>>[
          customers,
          stamps,
          heldAccounts,
          heldMoves,
          cakes,
          shelfItems,
          bookLoans,
          shifts,
          shiftBreaks,
        ]) {
          await m.createTable(table);
        }
        for (final index in [
          ordersByCustomer,
          paymentsByMethod,
          stampsByCustomer,
          stampsByOrder,
          heldByCustomer,
          heldMovesByAccount,
          heldMovesByTime,
          linesByItem,
          shiftsByTime,
          breaksByShift,
        ]) {
          await m.createIndex(index);
        }
      }
      // Reads whole orders, so it needs every newer column in place.
      if (from < 12) await fillTotals();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  /// Where the order being built is kept.
  static const draftKey = 'device.draft';

  /// Set while restored photos still have to be put in place.
  static const photosPendingKey = 'device.photosPending';
}

/// One receipt photo, with what the gallery shows beside it.
final class PaymentPhotoEntry {
  const PaymentPhotoEntry({
    required this.id,
    required this.fileName,
    required this.takenAt,
    required this.paymentId,
    required this.methodId,
    required this.methodName,
    required this.amount,
    required this.paidAt,
    required this.orderId,
    required this.orderNumber,
    this.reference,
    this.verified = false,
    this.customerName,
  });

  final int id;
  final String fileName;
  final DateTime takenAt;
  final String paymentId;
  final String methodId;
  final String methodName;
  final Money amount;
  final DateTime paidAt;
  final String? reference;
  final bool verified;
  final String orderId;
  final int orderNumber;
  final String? customerName;
}

/// An online payment still to be found in the wallet or bank app.
final class UncheckedPayment {
  const UncheckedPayment({
    required this.paymentId,
    required this.what,
    required this.methodName,
    required this.amount,
    required this.at,
    this.reference,
  });

  final String paymentId;

  /// What it paid for: "Order #12" or "Gift voucher for Ana".
  final String what;
  final String methodName;
  final Money amount;
  final DateTime at;
  final String? reference;
}
