import 'cake.dart';
import 'discount.dart';
import 'money.dart';
import 'order_line.dart';
import 'payment.dart';
import 'prep.dart';
import 'refund.dart';
import 'shelf.dart';
import 'tax.dart';

/// Why an order was saved without being paid.
enum PayLater {
  /// Same-day tab, paid before the customer leaves.
  tab,

  /// Charged to a known customer's account, settled on another day.
  account,
}

/// How the customer gets the order.
enum OrderType {
  dineIn('Dine-in'),
  takeOut('Take-out'),
  pickUp('Pick-up'),
  delivery('Delivery');

  const OrderType(this.label);
  final String label;
}

enum OrderStatus {
  /// Still being built at the register.
  open,

  /// Saved to pay later, nothing paid yet.
  unpaid,

  /// Some of it paid.
  partlyPaid,
  paid,
  voided,
}

/// A customer's order and the money received for it.
final class Order {
  Order({
    required this.id,
    required this.number,
    required this.createdAt,
    required this.lines,
    this.customerName,
    this.customerId,
    this.payLater,
    this.payments = const [],
    this.refunds = const [],
    this.voidReason,
    this.staffId,
    this.discount,
    this.prepStage = PrepStage.queued,
    this.prepAt,
    this.type = OrderType.dineIn,
    this.channel,
    this.tableId,
    this.vatStatus = VatStatus.vatRegistered,
  }) {
    if (payLater != null &&
        (customerName == null || customerName!.trim().isEmpty)) {
      throw ArgumentError('A pay-later order needs the customer\'s name');
    }
    if (payLater == PayLater.account && customerId == null) {
      throw ArgumentError('Charging to an account needs a customer record');
    }
    if (paid > total) {
      throw ArgumentError('Payments are more than the order total');
    }
  }

  final String id;
  final int number;
  final DateTime createdAt;
  final List<OrderLine> lines;
  final String? customerName;
  final String? customerId;
  final PayLater? payLater;
  final List<Payment> payments;

  /// Money given back, oldest first.
  final List<Refund> refunds;
  final String? voidReason;

  /// Who took the order.
  final String? staffId;

  /// A senior/PWD or promo discount, if any.
  final OrderDiscount? discount;

  /// Where it is on the making queue, and since when.
  final PrepStage prepStage;
  final DateTime? prepAt;

  final OrderType type;

  /// The delivery app it came through, by name.
  final String? channel;

  /// "Take-out", or "Delivery, Foodpanda".
  String get typeLabel =>
      channel == null ? type.label : '${type.label}, $channel';

  /// False for things handed over as they are: beans, books, and cakes
  /// already made.
  bool get needsMaking => lines.any(
    (l) =>
        l.item.categoryId != ShelfItem.categoryId &&
        l.item.categoryId != CakeOrder.categoryId,
  );

  /// The table it was ordered at, for dine-in.
  final String? tableId;

  /// Whether the café was VAT-registered when the order was made, so a
  /// later change in Settings never rewrites past receipts.
  final VatStatus vatStatus;

  /// Moves it on the making queue.
  Order withPrep(PrepStage stage, DateTime at) =>
      _copy(prepStage: stage, prepAt: at);

  /// The menu prices added up, before any discount.
  Money get subtotal => Money.sum(lines.map((l) => l.total));

  /// VAT and discounts, as written on the receipt.
  BillTotals get bill => billFor(lines, discount, vatStatus: vatStatus);

  /// What the customer pays, after any discount.
  Money get total => bill.amountDue;

  /// What one line brought in: its share of the total after discounts.
  Money netOf(OrderLine line) =>
      subtotal.isZero
          ? Money.zero
          : line.total.scale(total.centavos, subtotal.centavos);
  Money get paid => Money.sum(payments.map((p) => p.amount));
  Money get refunded => Money.sum(refunds.map((r) => r.amount));

  /// What the café keeps from this order.
  Money get netPaid => paid - refunded;

  /// How much can still be given back by [method]: what was paid that
  /// way (never the change) less what was already refunded that way.
  Money refundableBy(PaymentMethod method) =>
      Money.sum(
        payments.where((p) => p.method.id == method.id).map((p) => p.amount),
      ) -
      Money.sum(
        refunds.where((r) => r.method.id == method.id).map((r) => r.amount),
      );

  /// Gives money back the way it was paid. A partial refund (a spilled
  /// drink, a wrong size) leaves the order paid.
  Order refund({
    required PaymentMethod method,
    required Money amount,
    required DateTime at,
    required String reason,
    String? staffId,
  }) {
    if (isVoided) throw StateError('Order #$number is voided');
    final left = refundableBy(method);
    if (amount > left) {
      throw ArgumentError.value(
        amount,
        'amount',
        'is more than the ${left.format()} paid by ${method.name}',
      );
    }
    return _copy(
      refunds: [
        ...refunds,
        Refund(
          orderId: id,
          method: method,
          amount: amount,
          at: at,
          reason: reason,
          staffId: staffId,
        ),
      ],
    );
  }

  /// Refunds whatever is left on every method it was paid with, then
  /// voids the order.
  Order voidWithRefunds(
    String reason, {
    required DateTime at,
    String? staffId,
  }) {
    if (isVoided) throw StateError('Order #$number is already voided');
    var order = this;
    final methods = <String, PaymentMethod>{
      for (final p in payments) p.method.id: p.method,
    };
    for (final m in methods.values) {
      final left = order.refundableBy(m);
      if (left > Money.zero) {
        order = order.refund(
          method: m,
          amount: left,
          at: at,
          reason: reason,
          staffId: staffId,
        );
      }
    }
    return order.voided(reason);
  }

  /// What is still owed. Zero for voided orders.
  Money get balance => isVoided ? Money.zero : total - paid;

  bool get isVoided => voidReason != null;

  /// Nothing left to collect. A free order is settled from the start.
  bool get isSettled => !isVoided && balance.isZero;

  /// Part of it was given up on, so it was never fully paid.
  bool get isWrittenOff =>
      payments.any((p) => p.method.kind == PaymentKind.writtenOff);

  OrderStatus get status {
    if (isVoided) return OrderStatus.voided;
    // A free drink or a full discount leaves nothing to pay.
    if (subtotal > Money.zero && balance.isZero) return OrderStatus.paid;
    if (paid > Money.zero) return OrderStatus.partlyPaid;
    if (payLater != null) return OrderStatus.unpaid;
    return OrderStatus.open;
  }

  /// Records a payment. Cash may be more than the balance (change is given);
  /// any other method must not be more than what is owed.
  Order pay({
    required String paymentId,
    required PaymentMethod method,
    required Money tendered,
    required DateTime at,
    String? reference,
    String? staffId,
    Money? portion,
  }) {
    if (isVoided) throw StateError('Order #$number is voided');
    if (balance.isZero) throw StateError('Order #$number is already paid');
    // Paying one part of a split bill: change is worked out on the part.
    final due = portion == null || portion > balance ? balance : portion;
    if (due <= Money.zero) {
      throw ArgumentError.value(portion, 'portion', 'must be more than zero');
    }
    // Cash can be more than the balance: the extra comes back as change.
    if (method.kind != PaymentKind.cash && tendered > due) {
      throw ArgumentError.value(
        tendered,
        'tendered',
        'is more than the ${due.format()} owed',
      );
    }
    final amount = tendered < due ? tendered : due;
    return _copy(
      payments: [
        ...payments,
        Payment(
          id: paymentId,
          orderId: id,
          method: method,
          amount: amount,
          tendered: tendered,
          at: at,
          reference: reference,
          staffId: staffId,
        ),
      ],
    );
  }

  /// Gives up on what is still owed. The order stays in sales, and the
  /// amount shows as a loss.
  Order writeOff({
    required String paymentId,
    required String reason,
    required DateTime at,
    String? staffId,
  }) {
    if (reason.trim().isEmpty) throw ArgumentError('A reason is required');
    return pay(
      paymentId: paymentId,
      method: PaymentMethod.writtenOff,
      tendered: balance,
      at: at,
      reference: reason.trim(),
      staffId: staffId,
    );
  }

  /// Saves the order to be paid later.
  Order savePayLater(
    PayLater kind, {
    required String customerName,
    String? customerId,
  }) => _copy(
    payLater: kind,
    customerName: customerName,
    customerId: customerId ?? this.customerId,
  );

  /// Applies, changes or (with null) removes the discount. Only before
  /// any payment, so money already received always matches the bill.
  Order withDiscount(OrderDiscount? discount) {
    if (payments.isNotEmpty) {
      throw StateError('Order #$number already has payments');
    }
    return _copy(discount: () => discount);
  }

  /// Replaces what was ordered, for adding items to a saved order. Only
  /// before any payment, like [withDiscount].
  Order withLines(List<OrderLine> lines, {OrderType? type}) {
    if (payments.isNotEmpty) {
      throw StateError('Order #$number already has payments');
    }
    if (lines.isEmpty) throw ArgumentError('An order needs at least one item');
    return _copy(lines: lines, type: type);
  }

  /// Moves it to another table, or (with null) off any table.
  Order atTable(String? tableId) => _copy(tableId: () => tableId);

  /// Takes in [other]'s items, for combining two unpaid orders at a
  /// table into one bill. Neither may have payments yet. The caller voids
  /// [other] ("Combined into #N").
  Order combinedWith(Order other) {
    if (other.id == id) {
      throw ArgumentError('Cannot combine an order with itself');
    }
    if (payments.isNotEmpty || other.payments.isNotEmpty) {
      throw StateError('Only unpaid orders can be combined');
    }
    if (isVoided || other.isVoided) {
      throw StateError('Voided orders cannot be combined');
    }
    if (discount != null || other.discount != null) {
      throw StateError('Remove the discounts first, then combine');
    }
    return withLines([...lines, ...other.lines]);
  }

  Order voided(String reason) {
    if (reason.trim().isEmpty) throw ArgumentError('A reason is required');
    if (netPaid > Money.zero) {
      throw StateError('Refund the payments before voiding order #$number');
    }
    return _copy(voidReason: reason.trim());
  }

  Order _copy({
    List<OrderLine>? lines,
    List<Payment>? payments,
    List<Refund>? refunds,
    PayLater? payLater,
    String? customerName,
    String? customerId,
    String? voidReason,
    OrderDiscount? Function()? discount,
    PrepStage? prepStage,
    DateTime? prepAt,
    OrderType? type,
    String? Function()? tableId,
  }) => Order(
    id: id,
    number: number,
    createdAt: createdAt,
    lines: lines ?? this.lines,
    customerName: customerName ?? this.customerName,
    customerId: customerId ?? this.customerId,
    payLater: payLater ?? this.payLater,
    payments: payments ?? this.payments,
    refunds: refunds ?? this.refunds,
    voidReason: voidReason ?? this.voidReason,
    staffId: staffId,
    discount: discount == null ? this.discount : discount(),
    prepStage: prepStage ?? this.prepStage,
    prepAt: prepAt ?? this.prepAt,
    type: type ?? this.type,
    channel: channel,
    tableId: tableId == null ? this.tableId : tableId(),
    vatStatus: vatStatus,
  );
}

/// Splits one payment across a customer's unpaid orders, oldest first.
/// Returns how much goes to each order id; any amount left over (more
/// than everything owed) is not allocated.
Map<String, Money> allocateOldestFirst(Iterable<Order> orders, Money amount) {
  final owed =
      orders.where((o) => o.balance > Money.zero).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final result = <String, Money>{};
  var left = amount;
  for (final order in owed) {
    if (left <= Money.zero) break;
    final part = left < order.balance ? left : order.balance;
    result[order.id] = part;
    left -= part;
  }
  return result;
}

/// Pays several orders with one payment of [amount], oldest first. Returns
/// only the orders that got some of it. Cash handed over beyond [amount]
/// is change, noted on the last payment.
List<Order> settleOldestFirst(
  Iterable<Order> orders, {
  required Money amount,
  required Money tendered,
  required PaymentMethod method,
  required DateTime at,
  required String Function() newId,
  String? reference,
  String? staffId,
}) {
  final shares = allocateOldestFirst(orders, amount);
  if (Money.sum(shares.values) != amount) {
    throw ArgumentError.value(amount, 'amount', 'is more than is owed');
  }
  final change = tendered - amount;
  if (change.isNegative) {
    throw ArgumentError.value(tendered, 'tendered', 'must cover the amount');
  }
  final byId = {for (final o in orders) o.id: o};
  return [
    for (final (i, MapEntry(:key, :value)) in shares.entries.indexed)
      byId[key]!.pay(
        paymentId: newId(),
        method: method,
        tendered: i == shares.length - 1 ? value + change : value,
        portion: value,
        at: at,
        reference: reference,
        staffId: staffId,
      ),
  ];
}

/// How old unpaid balances are.
enum UnpaidAge {
  today('Today'),
  week('1–7 days'),
  month('8–30 days'),
  older('Over 30 days');

  const UnpaidAge(this.label);
  final String label;

  /// [days] is whole business days since the order was made.
  static UnpaidAge of(int days) => switch (days) {
    <= 0 => today,
    <= 7 => week,
    <= 30 => month,
    _ => older,
  };
}
