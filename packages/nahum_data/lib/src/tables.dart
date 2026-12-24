import 'package:drift/drift.dart';

/// All money columns hold whole centavos. Names and prices are copied onto
/// each order when it is made, so editing the menu later never changes
/// past sales or receipts.
///
/// Times are stored as text with their time zone, and Drift compares them
/// through JULIANDAY, so the indexes used for periods are on that.

@TableIndex(name: 'orders_by_date', columns: {#businessDate, #number})
@TableIndex(name: 'orders_by_time', columns: {#createdAt})
@TableIndex(name: 'orders_by_table', columns: {#tableId})
@TableIndex(name: 'orders_pay_later', columns: {#payLater})
@DataClassName('OrderRow')
class Orders extends Table {
  TextColumn get id => text()();
  IntColumn get number => integer()();

  /// The business day the order belongs to, as yyyy-mm-dd.
  TextColumn get businessDate => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get customerName => text().nullable()();
  TextColumn get customerId => text().nullable()();

  /// 'tab' or 'account' when saved to pay later.
  TextColumn get payLater => text().nullable()();
  TextColumn get voidReason => text().nullable()();

  /// Who took the order (added in schema 4).
  TextColumn get staffId => text().nullable()();

  /// queued/making/ready/done on the making queue, and since when
  /// (added in schema 7). Only [PosDatabase.setPrepStage] changes it.
  TextColumn get prepStage => text().withDefault(const Constant('queued'))();
  DateTimeColumn get prepAt => dateTime().nullable()();

  /// dineIn/takeOut/pickUp/delivery (added in schema 8).
  TextColumn get orderType => text().withDefault(const Constant('dineIn'))();

  /// The table it was ordered at (added in schema 9).
  TextColumn get tableId => text().nullable()();

  /// vatRegistered or nonVat when the order was made (added in schema 10).
  TextColumn get vatStatus =>
      text().withDefault(const Constant('vatRegistered'))();

  /// What was charged, kept so reports can be added up by the database and
  /// later rule changes never touch past sales (added in schema 12): menu
  /// prices, the amount due, and the VAT in it.
  IntColumn get gross => integer().withDefault(const Constant(0))();
  IntColumn get total => integer().withDefault(const Constant(0))();
  IntColumn get vat => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'lines_by_order', columns: {#orderId})
@DataClassName('OrderLineRow')
class OrderLines extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get orderId =>
      text().references(Orders, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get itemId => text()();
  TextColumn get itemName => text()();
  TextColumn get categoryId => text()();
  TextColumn get station => text()();
  TextColumn get variantId => text()();
  TextColumn get variantName => text()();
  IntColumn get variantPrice => integer()();
  IntColumn get quantity => integer()();

  /// The line's share of the order's total (added in schema 12).
  IntColumn get net => integer().withDefault(const Constant(0))();

  /// What the line used, as {ingredient: [amount, value]}, and what it
  /// cost to make when that was fully known (added in schema 13).
  TextColumn get used => text().nullable()();
  IntColumn get cost => integer().nullable()();
  TextColumn get note => text().nullable()();
}

@TableIndex(name: 'modifiers_by_line', columns: {#lineId})
@DataClassName('LineModifierRow')
class LineModifiers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get lineId =>
      integer().references(OrderLines, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get modifierId => text()();
  TextColumn get name => text()();
  IntColumn get price => integer()();
}

@TableIndex(name: 'payments_by_order', columns: {#orderId})
@TableIndex.sql('CREATE INDEX payments_by_time ON payments (JULIANDAY("at"))')
@DataClassName('PaymentRow')
class Payments extends Table {
  TextColumn get id => text()();
  TextColumn get orderId => text().references(Orders, #id)();
  TextColumn get methodId => text()();
  TextColumn get methodName => text()();
  TextColumn get methodKind => text()();
  IntColumn get feeBasisPoints => integer().withDefault(const Constant(0))();
  IntColumn get amount => integer()();
  IntColumn get tendered => integer()();
  DateTimeColumn get at => dateTime()();
  TextColumn get reference => text().nullable()();
  TextColumn get staffId => text().nullable()();
  BoolColumn get verified => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// A photo of the customer's payment receipt (GCash, Maya, bank slip),
/// kept as an image file in the app's own folder. Only the file name is
/// stored, so a restored backup finds its photos wherever the folder is.
@TableIndex(name: 'photos_by_payment', columns: {#paymentId})
@DataClassName('PaymentPhotoRow')
class PaymentPhotos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get paymentId =>
      text().references(Payments, #id, onDelete: KeyAction.cascade)();
  TextColumn get fileName => text().unique()();
  DateTimeColumn get takenAt => dateTime()();
}

/// The number of the handwritten receipt written for an order, as printed
/// in the café's booklet. Not unique: a new booklet may start over.
@TableIndex(name: 'receipts_by_number', columns: {#number})
@TableIndex(name: 'receipts_by_time', columns: {#recordedAt})
@DataClassName('ReceiptNumberRow')
class ReceiptNumbers extends Table {
  TextColumn get orderId =>
      text().references(Orders, #id, onDelete: KeyAction.cascade)();
  TextColumn get number => text()();
  DateTimeColumn get recordedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {orderId};
}

/// People who use the register. PINs are stored only as salted hashes.
@DataClassName('StaffRow')
class StaffMembers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get role => text()();
  TextColumn get pinSalt => text()();
  TextColumn get pinHash => text()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// An order's discount: 'statutory' (senior, PWD...) or 'manual' (promo,
/// employee meal, other).
@DataClassName('OrderDiscountRow')
class OrderDiscounts extends Table {
  TextColumn get orderId =>
      text().references(Orders, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text()();

  /// Statutory: diners sharing the bill, or the discounted line positions
  /// as "0,2".
  IntColumn get diners => integer().nullable()();
  TextColumn get lineIndexes => text().nullable()();

  /// Which version of the discount rules it was worked out with (added in
  /// schema 11; everything before then used version 1).
  IntColumn get ruleVersion => integer().withDefault(const Constant(1))();

  /// Manual: promo/employeeMeal/other, the reason, and percent or amount.
  TextColumn get manualKind => text().nullable()();
  TextColumn get reason => text().nullable()();
  IntColumn get percentBasisPoints => integer().nullable()();
  IntColumn get amount => integer().nullable()();

  @override
  Set<Column> get primaryKey => {orderId};
}

/// The IDs behind a statutory discount, kept for the BIR.
@TableIndex(name: 'holders_by_order', columns: {#orderId})
@DataClassName('DiscountHolderRow')
class DiscountHolders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get orderId =>
      text().references(Orders, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get type => text()();
  TextColumn get idNumber => text()();
  TextColumn get name => text()();
}

@TableIndex.sql(
  'CREATE INDEX movements_by_time ON cash_movements (JULIANDAY("at"))',
)
@DataClassName('CashMovementRow')
class CashMovements extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()();
  IntColumn get amount => integer()();
  DateTimeColumn get at => dateTime()();
  TextColumn get reason => text()();
}

@TableIndex(name: 'refunds_by_order', columns: {#orderId})
@TableIndex.sql('CREATE INDEX refunds_by_time ON refunds (JULIANDAY("at"))')
@DataClassName('RefundRow')
class Refunds extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get orderId => text().references(Orders, #id)();
  TextColumn get methodId => text()();
  TextColumn get methodName => text()();
  TextColumn get methodKind => text()();
  IntColumn get amount => integer()();
  DateTimeColumn get at => dateTime()();
  TextColumn get reason => text()();
  TextColumn get staffId => text().nullable()();
}

/// The floor plan. Removed tables are kept (inactive) for past orders.
@DataClassName('CafeTableRow')
class CafeTables extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get area => text()();
  IntColumn get seats => integer()();
  IntColumn get minimumSpend => integer().nullable()();
  IntColumn get position => integer()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Guests seated at a table, until it is cleared.
@TableIndex(name: 'sessions_by_table', columns: {#tableId})
@DataClassName('TableSessionRow')
class TableSessions extends Table {
  TextColumn get id => text()();
  TextColumn get tableId => text().references(CafeTables, #id)();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Café details and other settings, as text.
@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Small things the app remembers between runs, such as the order being
/// built. Keys starting with "device." belong to this device and are not
/// replaced when a backup is restored.
@DataClassName('AppStateRow')
class AppState extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// The menu, edited in the app, as one JSON document (a single row).
@DataClassName('MenuDocumentRow')
class MenuDocuments extends Table {
  IntColumn get id => integer()();
  TextColumn get json => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A GCash/Maya QR code picture to show customers when they pay.
@DataClassName('PaymentQrRow')
class PaymentQrs extends Table {
  TextColumn get methodId => text()();
  BlobColumn get image => blob()();

  @override
  Set<Column> get primaryKey => {methodId};
}

@TableIndex.sql('CREATE INDEX expenses_by_time ON expenses (JULIANDAY("at"))')
@DataClassName('ExpenseRow')
class Expenses extends Table {
  TextColumn get id => text()();
  DateTimeColumn get at => dateTime()();
  TextColumn get category => text()();
  TextColumn get description => text()();
  IntColumn get amount => integer()();
  BoolColumn get fromDrawer => boolean()();
  TextColumn get staffId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The activity log: sensitive actions, only ever added to.
@TableIndex.sql('CREATE INDEX log_by_time ON audit_log (JULIANDAY("at"))')
@DataClassName('AuditRow')
class AuditLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get at => dateTime()();
  TextColumn get action => text()();
  TextColumn get detail => text()();
  TextColumn get staffId => text().nullable()();
  TextColumn get orderId => text().nullable()();
  IntColumn get amount => integer().nullable()();
}

/// One row per business day: the starting cash and how the day closed.
@DataClassName('BusinessDayRow')
class BusinessDays extends Table {
  TextColumn get date => text()();
  IntColumn get float => integer()();
  DateTimeColumn get openedAt => dateTime()();
  DateTimeColumn get closedAt => dateTime().nullable()();
  IntColumn get countedCash => integer().nullable()();
  TextColumn get closingNote => text().nullable()();

  @override
  Set<Column> get primaryKey => {date};
}

/// Who the café buys from (added in schema 13).
@DataClassName('SupplierRow')
class Suppliers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get contact => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// What orders use up. Amounts everywhere are thousandths of the unit
/// (added in schema 13).
@DataClassName('IngredientRow')
class Ingredients extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get unit => text()();
  TextColumn get packName => text().withDefault(const Constant(''))();
  IntColumn get packSize => integer().nullable()();
  TextColumn get supplierId => text().nullable()();
  IntColumn get lowAt => integer().nullable()();
  IntColumn get target => integer().nullable()();
  BoolColumn get autoSoldOut => boolean().withDefault(const Constant(false))();

  /// Always the sum of its movements; kept here so a sale reads one row.
  IntColumn get onHand => integer().withDefault(const Constant(0))();

  /// Average price of a thousand units, once known.
  IntColumn get cost => integer().nullable()();

  /// How much one batch makes, when it is made here.
  IntColumn get batchMakes => integer().nullable()();
  DateTimeColumn get countedAt => dateTime().nullable()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// What goes into each size of an item, or into a batch: then [itemId]
/// is empty and [variantId] is the ingredient being made.
@DataClassName('RecipeLineRow')
class RecipeLines extends Table {
  TextColumn get itemId => text()();
  TextColumn get variantId => text()();
  TextColumn get ingredientId => text().references(Ingredients, #id)();
  IntColumn get amount => integer()();

  @override
  Set<Column> get primaryKey => {itemId, variantId, ingredientId};
}

/// What an add-on uses: [amount] more of the ingredient or, when it
/// [replaces] another, [percent] as much of it instead.
@DataClassName('AddOnPartRow')
class AddOnParts extends Table {
  TextColumn get modifierId => text()();
  IntColumn get position => integer()();
  TextColumn get ingredientId => text().references(Ingredients, #id)();
  IntColumn get amount => integer().nullable()();
  @ReferenceName('replacedBy')
  TextColumn get replaces => text().nullable().references(Ingredients, #id)();
  IntColumn get percent => integer().nullable()();

  @override
  Set<Column> get primaryKey => {modifierId, position};
}

/// Every change to stock. What orders use is added up into one row per
/// ingredient and business day, so years of sales stay small; each order
/// line keeps its own share in [OrderLines.used].
@TableIndex(name: 'stock_by_date', columns: {#businessDate, #kind})
@TableIndex(name: 'stock_by_ingredient', columns: {#ingredientId, #at})
@DataClassName('StockMovementRow')
class StockMovements extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get at => dateTime()();
  TextColumn get businessDate => text()();
  TextColumn get ingredientId => text().references(Ingredients, #id)();
  TextColumn get kind => text()();
  IntColumn get amount => integer()();
  IntColumn get value => integer()();
  TextColumn get reason => text().nullable()();
  TextColumn get deliveryId => text().nullable()();
  TextColumn get orderId => text().nullable()();
  TextColumn get staffId => text().nullable()();
}

/// A delivery that was received, and the expense it was paid with.
@DataClassName('DeliveryRow')
class Deliveries extends Table {
  TextColumn get id => text()();
  DateTimeColumn get at => dateTime()();

  /// Copied, so removing a supplier keeps the history readable.
  TextColumn get supplierName => text().nullable()();
  IntColumn get total => integer()();
  TextColumn get expenseId => text().nullable()();
  TextColumn get staffId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
