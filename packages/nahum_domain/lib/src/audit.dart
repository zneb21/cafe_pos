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
  wrongPin('Wrong PIN');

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
    this.approvedById,
    this.orderId,
    this.amount,
  }) : detail = detail.trim();

  final DateTime at;
  final AuditAction action;

  /// Plain words: "Order #12: Customer changed their mind".
  final String detail;

  /// Who was signed in.
  final String? staffId;

  /// The owner or manager whose PIN allowed it, when that was needed.
  final String? approvedById;
  final String? orderId;
  final Money? amount;
}
