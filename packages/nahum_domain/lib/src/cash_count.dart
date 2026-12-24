import 'money.dart';

/// What a closed day's drawer held, beside what it should have.
final class CashCount {
  const CashCount({
    required this.day,
    required this.expected,
    required this.counted,
    this.note,
  });

  final DateTime day;
  final Money expected;
  final Money counted;
  final String? note;

  /// Below zero when cash was missing.
  Money get difference => counted - expected;
}

/// Philippine bills and coins, largest first.
const pesoPieces = [
  Money.pesos(1000),
  Money.pesos(500),
  Money.pesos(200),
  Money.pesos(100),
  Money.pesos(50),
  Money.pesos(20),
  Money.pesos(10),
  Money.pesos(5),
  Money.pesos(1),
  Money(25),
  Money(5),
];

/// The value of [pieces]: how many there are of each.
Money piecesTotal(Map<Money, int> pieces) => Money.sum([
  for (final MapEntry(:key, :value) in pieces.entries)
    Money(key.centavos * value),
]);

/// Which of [pieces] go to the safe so at least [float] stays for change.
/// The largest go first, and only bills of ₱50 and up: small bills and coins
/// are what change needs.
Map<Money, int> piecesForSafe(Map<Money, int> pieces, Money float) {
  var spare = piecesTotal(pieces).centavos - float.centavos;
  final safe = <Money, int>{};
  for (final p in pieces.keys.toList()..sort((a, b) => b.compareTo(a))) {
    if (p < const Money.pesos(50) || spare < p.centavos) continue;
    final fit = spare ~/ p.centavos;
    final n = fit < pieces[p]! ? fit : pieces[p]!;
    if (n == 0) continue;
    safe[p] = n;
    spare -= n * p.centavos;
  }
  return safe;
}
