import 'money.dart';
import 'payment.dart';

/// Money given back to a customer, by the method they paid with.
final class Refund {
  Refund({
    required this.orderId,
    required this.method,
    required this.amount,
    required this.at,
    required String reason,
    this.staffId,
    this.approvedById,
  }) : reason = reason.trim() {
    if (amount <= Money.zero) {
      throw ArgumentError.value(amount, 'amount', 'must be more than zero');
    }
    if (this.reason.isEmpty) throw ArgumentError('A reason is required');
  }

  final String orderId;
  final PaymentMethod method;
  final Money amount;
  final DateTime at;
  final String reason;

  /// Who gave it, and the owner or manager whose PIN allowed it.
  final String? staffId;
  final String? approvedById;
}
