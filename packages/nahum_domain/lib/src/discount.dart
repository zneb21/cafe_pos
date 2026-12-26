import 'money.dart';
import 'order_line.dart';
import 'tax.dart';

/// Someone whose ID gives a statutory discount: senior citizen, PWD and
/// the like. The ID number and name are kept when they were given; a busy
/// counter may leave either of them empty.
final class DiscountHolder {
  DiscountHolder({required this.type, String idNumber = '', String name = ''})
    : idNumber = idNumber.trim(),
      name = name.trim();

  final SpecialDiscountType type;
  final String idNumber;
  final String name;

  /// What is known of them, e.g. "SC ID No. 123  ·  Lola Remy".
  String get label => [
    idNumber.isEmpty ? '${type.code} ID' : '${type.code} ID No. $idNumber',
    if (name.isNotEmpty) name,
  ].join('  ·  ');
}

/// The one discount an order can have. A statutory discount and a promo
/// cannot be combined: the customer gets one or the other.
sealed class OrderDiscount {
  const OrderDiscount();
}

/// 20% off the holders' share of the bill, with the VAT removed first for
/// the IDs that are VAT-exempt.
///
/// - Only [holders] (and no [diners]): the whole order is theirs.
/// - [diners]: a shared bill; their share is holders ÷ diners.
/// - [lineIndexes]: only those lines are theirs.
final class StatutoryDiscount extends OrderDiscount {
  StatutoryDiscount({
    required this.holders,
    this.diners,
    this.lineIndexes,
    this.ruleVersion = currentRule,
  }) {
    if (holders.isEmpty) throw ArgumentError('At least one ID is required');
    if (diners != null && diners! < holders.length) {
      throw ArgumentError('There are fewer diners than discount holders');
    }
    if (lineIndexes != null && lineIndexes!.isEmpty) {
      throw ArgumentError('Choose at least one item');
    }
  }

  /// How the discount is worked out, kept with the order so a later
  /// correction never changes what past customers were charged.
  ///
  /// 1: VAT removed for every ID (before 26 Dec 2026).
  /// 2: VAT stays for IDs that are not VAT-exempt (NAAC).
  static const currentRule = 2;
  final int ruleVersion;

  final List<DiscountHolder> holders;
  final int? diners;
  final List<int>? lineIndexes;

  /// The VAT-inclusive part of the order that belongs to the holders.
  Money eligibleGross(List<OrderLine> lines) {
    if (lineIndexes != null) {
      for (final i in lineIndexes!) {
        if (i < 0 || i >= lines.length) {
          throw RangeError.index(i, lines, 'lineIndexes');
        }
      }
      return Money.sum(lineIndexes!.toSet().map((i) => lines[i].total));
    }
    final gross = Money.sum(lines.map((l) => l.total));
    return groupEligibleShare(
      sharedGross: gross,
      eligibleDiners: holders.length,
      totalDiners: diners ?? holders.length,
    );
  }

  /// Whether [holder]'s share has its VAT taken off.
  bool isVatExempt(DiscountHolder holder) =>
      ruleVersion < 2 || holder.type.vatExempt;

  /// The part of [eligibleGross] that keeps its VAT; the holders share
  /// equally.
  Money eligibleWithVat(List<OrderLine> lines) => eligibleGross(
    lines,
  ).scale(holders.where((h) => !isVatExempt(h)).length, holders.length);
}

enum ManualDiscountKind {
  promo('Promo'),
  employeeMeal('Employee meal'),
  other('Other'),
  stampCard('Stamp card'),
  birthday('Birthday treat');

  /// The kinds a person picks and explains; the rest come from a
  /// customer's card.
  static const chosen = [promo, employeeMeal, other];

  bool get isFreeDrink => this == stampCard || this == birthday;

  const ManualDiscountKind(this.label);
  final String label;
}

/// A promo, employee meal or other discount, always with a reason.
final class ManualDiscount extends OrderDiscount {
  ManualDiscount({
    required this.kind,
    String reason = '',
    this.percentBasisPoints,
    this.amount,
  }) : reason = reason.trim() {
    if ((percentBasisPoints == null) == (amount == null)) {
      throw ArgumentError('Give either a percent or an amount');
    }
    if (percentBasisPoints != null &&
        (percentBasisPoints! <= 0 || percentBasisPoints! > 10000)) {
      throw ArgumentError.value(percentBasisPoints, 'percentBasisPoints');
    }
    if (amount != null && amount! <= Money.zero) {
      throw ArgumentError.value(amount, 'amount', 'must be more than zero');
    }
  }

  final ManualDiscountKind kind;

  /// Empty when nobody wrote one.
  final String reason;

  String get label => reason.isEmpty ? kind.label : '${kind.label}: $reason';

  /// 1000 = 10%.
  final int? percentBasisPoints;
  final Money? amount;

  /// How much comes off [gross], never more than the bill.
  Money amountOff(Money gross) {
    if (percentBasisPoints != null) return gross.percent(percentBasisPoints!);
    return amount! < gross ? amount! : gross;
  }
}

/// The bill for [lines] with [discount] applied.
BillTotals billFor(
  List<OrderLine> lines,
  OrderDiscount? discount, {
  VatStatus vatStatus = VatStatus.vatRegistered,
}) {
  final gross = Money.sum(lines.map((l) => l.total));
  return switch (discount) {
    null => computeBill(grossSales: gross, vatStatus: vatStatus),
    final StatutoryDiscount d => computeBill(
      grossSales: gross,
      eligibleGross: d.eligibleGross(lines),
      eligibleWithVat: d.eligibleWithVat(lines),
      vatStatus: vatStatus,
    ),
    final ManualDiscount d => computeBill(
      grossSales: gross,
      otherDiscount: d.amountOff(gross),
      vatStatus: vatStatus,
    ),
  };
}
