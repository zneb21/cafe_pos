import 'money.dart';

/// Sensitive things that are always written down.
enum AuditAction {
  orderVoided('Voided an order'),
  refundGiven('Gave a refund'),
  discountGiven('Gave a discount'),
  dayReopened('Reopened the day'),
  dayClosed('Closed the day'),
  staffAdded('Added staff'),
  staffChanged('Changed staff'),
  wrongPin('Wrong password'),
  expenseRemoved('Removed an expense'),
  menuChanged('Changed the menu'),
  settingsChanged('Changed settings'),
  stockReceived('Received a delivery'),
  stockWasted('Threw away stock'),
  stockCounted('Counted stock'),
  stockChanged('Changed stock or recipes'),
  accountChanged('Changed a customer account'),
  debtWrittenOff('Gave up on an unpaid order'),
  moneyHeld('Took money for later'),
  heldReturned('Gave back money held for later'),
  stampsChanged('Changed stamps by hand'),
  customerRemoved('Removed a customer'),
  cakeOrdered('Took a cake order'),
  cakeCancelled('Cancelled a cake order'),
  shelfChanged('Changed beans or books'),
  hoursChanged('Changed working hours'),
  practised('Practised'),
  dataRestored('Restored a backup');

  const AuditAction(this.label);
  final String label;
}

/// One line of the activity log. Entries are only ever added.
final class AuditEntry {
  AuditEntry({
    required this.at,
    required this.action,
    required String detail,
    this.staffId,
    this.orderId,
    this.amount,
  }) : detail = detail.trim();

  final DateTime at;
  final AuditAction action;

  /// Plain words: "Order #12: Customer changed their mind".
  final String detail;

  /// Who was signed in.
  final String? staffId;
  final String? orderId;
  final Money? amount;
}
