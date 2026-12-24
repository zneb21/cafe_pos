import 'money.dart';

/// Whether the café is VAT-registered with the BIR.
enum VatStatus { vatRegistered, nonVat }

/// Philippine VAT rate in basis points (12%).
const int vatRateBasisPoints = 1200;

/// Kinds of statutory 20% discount (senior citizen, person with disability,
/// and similar).
enum SpecialDiscountType {
  seniorCitizen('Senior Citizen', 'SC'),
  pwd('Person with Disability', 'PWD'),
  naac('National Athletes and Coaches', 'NAAC', vatExempt: false),
  soloParent('Solo Parent', 'SP'),
  medalOfValor('Medal of Valor', 'MOV');

  const SpecialDiscountType(this.label, this.code, {this.vatExempt = true});
  final String label;
  final String code;

  /// Whether the VAT comes off too. National athletes and coaches get the
  /// 20% only: VAT is still due on the discounted price (RR 13-2020).
  final bool vatExempt;
}

/// Splits a VAT-inclusive amount into the sale before VAT and the VAT.
({Money net, Money vat}) splitVat(Money vatInclusive) {
  final net = vatInclusive.scale(10000, 10000 + vatRateBasisPoints);
  return (net: net, vat: vatInclusive - net);
}

/// The money breakdown of a bill, as printed on the sales invoice
/// and counted in the X and Z readings.
final class BillTotals {
  const BillTotals({
    required this.grossSales,
    required this.vatableSales,
    required this.vatAmount,
    required this.vatExemptSales,
    required this.vatExemption,
    required this.specialDiscount,
    required this.amountDue,
    this.otherDiscount = Money.zero,
    this.vatOnDiscount = Money.zero,
  });

  /// Sum of the menu prices (VAT included).
  final Money grossSales;

  /// Sales subject to VAT, before VAT.
  final Money vatableSales;
  final Money vatAmount;

  /// The discounted customer's share, with VAT taken out.
  final Money vatExemptSales;

  /// VAT removed from the discounted share ("Less: VAT exemption").
  final Money vatExemption;

  /// The 20% statutory discount ("Less: 20% SC/PWD discount").
  final Money specialDiscount;

  /// A promo, employee meal or other discount taken off the price before
  /// VAT is worked out ("Less: discount").
  final Money otherDiscount;

  /// VAT no longer due because a 20% discount that keeps its VAT (NAAC)
  /// lowered the price it is worked out on ("Less: VAT on the discount").
  final Money vatOnDiscount;

  /// Always gross sales less every "Less:" line above.
  final Money amountDue;
}

/// Computes a bill where [eligibleGross] of [grossSales] belongs to
/// customers with a statutory 20% discount, and [otherDiscount] is a
/// promo or similar taken off the rest of the bill.
///
/// For a VAT-registered café the eligible share has its VAT removed first,
/// then 20% is taken off the VAT-exempt amount. For a non-VAT café the
/// 20% is taken off the eligible share directly.
///
/// [eligibleWithVat] is the part of [eligibleGross] whose discount keeps
/// its VAT: 20% comes off the price before VAT, and VAT is added back on
/// the discounted price.
BillTotals computeBill({
  required Money grossSales,
  Money eligibleGross = Money.zero,
  Money eligibleWithVat = Money.zero,
  VatStatus vatStatus = VatStatus.vatRegistered,
  int discountBasisPoints = 2000,
  Money otherDiscount = Money.zero,
}) {
  if (eligibleGross.isNegative || eligibleGross > grossSales) {
    throw ArgumentError.value(
      eligibleGross,
      'eligibleGross',
      'must be between zero and the gross sales',
    );
  }
  if (eligibleWithVat.isNegative || eligibleWithVat > eligibleGross) {
    throw ArgumentError.value(
      eligibleWithVat,
      'eligibleWithVat',
      'must be between zero and the eligible sales',
    );
  }
  if (otherDiscount.isNegative || otherDiscount > grossSales - eligibleGross) {
    throw ArgumentError.value(
      otherDiscount,
      'otherDiscount',
      'must be between zero and the undiscounted part of the bill',
    );
  }
  final regular = grossSales - eligibleGross - otherDiscount;

  if (vatStatus == VatStatus.nonVat) {
    final discount = eligibleGross.percent(discountBasisPoints);
    return BillTotals(
      grossSales: grossSales,
      vatableSales: Money.zero,
      vatAmount: Money.zero,
      vatExemptSales: Money.zero,
      vatExemption: Money.zero,
      specialDiscount: discount,
      otherDiscount: otherDiscount,
      amountDue: grossSales - otherDiscount - discount,
    );
  }

  final regularSplit = splitVat(regular);
  final eligibleSplit = splitVat(eligibleGross - eligibleWithVat);
  final discount = eligibleSplit.net.percent(discountBasisPoints);

  // 20% off the price before VAT, then VAT on what is left.
  final keptNet = splitVat(eligibleWithVat).net;
  final keptDiscount = keptNet.percent(discountBasisPoints);
  final keptBase = keptNet - keptDiscount;
  final keptVat = keptBase.percent(vatRateBasisPoints);
  final keptDue = keptBase + keptVat;

  return BillTotals(
    grossSales: grossSales,
    vatableSales: regularSplit.net + keptBase,
    vatAmount: regularSplit.vat + keptVat,
    vatExemptSales: eligibleSplit.net,
    vatExemption: eligibleSplit.vat,
    specialDiscount: discount + keptDiscount,
    otherDiscount: otherDiscount,
    vatOnDiscount: eligibleWithVat - keptDiscount - keptDue,
    amountDue: regular + eligibleSplit.net - discount + keptDue,
  );
}

/// The share of a shared bill that belongs to discounted diners when
/// items cannot be assigned to one person: `gross × eligible / diners`.
Money groupEligibleShare({
  required Money sharedGross,
  required int eligibleDiners,
  required int totalDiners,
}) {
  if (totalDiners <= 0 || eligibleDiners < 0 || eligibleDiners > totalDiners) {
    throw ArgumentError(
      'eligibleDiners must be between 0 and totalDiners, '
      'and totalDiners must be positive',
    );
  }
  return sharedGross.scale(eligibleDiners, totalDiners);
}
