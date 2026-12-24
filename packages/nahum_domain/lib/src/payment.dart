import 'money.dart';

/// How a payment method behaves in the money reports.
enum PaymentKind {
  /// Goes into the cash drawer.
  cash,

  /// GCash, Maya and similar: checked later against the wallet app.
  eWallet,

  /// Paid on an external card terminal.
  card,

  /// Bank transfer.
  bank,

  /// Gift voucher or store credit: money already received earlier.
  prepaid,

  other,

  /// Not a payment at all: money the café has given up on collecting.
  writtenOff;

  /// Whether money changed hands when this was recorded.
  bool get isMoney => this != prepaid && this != writtenOff;

  /// Whether the payment can be checked later against the wallet or bank
  /// app. A reference number and a receipt photo help but are optional.
  bool get hasReference => this == eWallet || this == card || this == bank;
}

/// A way to pay that the owner can turn on or off and rename.
final class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.name,
    required this.kind,
    this.feeBasisPoints = 0,
    this.enabled = true,
  });

  final String id;
  final String name;
  final PaymentKind kind;

  /// Optional fee the provider keeps, in basis points (230 = 2.3%), used
  /// only to estimate what actually reaches the café.
  final int feeBasisPoints;
  final bool enabled;

  Money estimatedFee(Money amount) => amount.percent(feeBasisPoints);

  static const cash = PaymentMethod(
    id: 'cash',
    name: 'Cash',
    kind: PaymentKind.cash,
  );
  static const gcash = PaymentMethod(
    id: 'gcash',
    name: 'GCash',
    kind: PaymentKind.eWallet,
  );
  static const maya = PaymentMethod(
    id: 'maya',
    name: 'Maya',
    kind: PaymentKind.eWallet,
  );
  static const card = PaymentMethod(
    id: 'card',
    name: 'Card',
    kind: PaymentKind.card,
  );
  static const bank = PaymentMethod(
    id: 'bank',
    name: 'Bank transfer',
    kind: PaymentKind.bank,
  );

  /// Closes what is still owed on an order that will never be paid.
  static const writtenOff = PaymentMethod(
    id: 'written-off',
    name: 'Written off',
    kind: PaymentKind.writtenOff,
  );

  /// The methods a new install starts with.
  static const defaults = [cash, gcash, maya, card, bank];
}

/// Money received for an order.
final class Payment {
  Payment({
    required this.id,
    required this.orderId,
    required this.method,
    required this.amount,
    required this.at,
    Money? tendered,
    this.reference,
    this.staffId,
    this.verified = false,
  }) : tendered = tendered ?? amount {
    if (amount <= Money.zero) {
      throw ArgumentError.value(amount, 'amount', 'must be more than zero');
    }
    if (this.tendered < amount) {
      throw ArgumentError.value(
        this.tendered,
        'tendered',
        'must cover the amount',
      );
    }
    if (method.kind != PaymentKind.cash && this.tendered != amount) {
      throw ArgumentError('Only cash payments can give change');
    }
  }

  final String id;
  final String orderId;
  final PaymentMethod method;

  /// The part of the order this payment pays.
  final Money amount;

  /// What the customer handed over. More than [amount] only for cash.
  final Money tendered;
  final DateTime at;
  final String? reference;
  final String? staffId;

  /// Ticked once the payment has been found in the wallet or bank app.
  final bool verified;

  Money get change => tendered - amount;

  Payment markVerified() => Payment(
    id: id,
    orderId: orderId,
    method: method,
    amount: amount,
    tendered: tendered,
    at: at,
    reference: reference,
    staffId: staffId,
    verified: true,
  );
}
