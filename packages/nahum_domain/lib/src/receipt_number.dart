/// Numbers printed in the café's handwritten receipt booklet, such as
/// "0123" or "A-0123". Only the last run of digits counts up.
final _trailingDigits = RegExp(r'(\d+)(?!.*\d)');

/// The number after [last], keeping its prefix and zero padding:
/// "0123" → "0124", "A-099" → "A-100". Null if [last] has no digits.
String? nextReceiptNumber(String? last) {
  if (last == null) return null;
  final match = _trailingDigits.firstMatch(last.trim());
  if (match == null) return null;
  final digits = match.group(1)!;
  final next = (int.parse(digits) + 1).toString().padLeft(digits.length, '0');
  return last.trim().replaceRange(match.start, match.end, next);
}

/// How many booklet numbers would be skipped by writing [next] after
/// [last]: 0 when [next] follows straight on, or when they cannot be
/// compared (different prefixes, no digits, or going backwards).
int skippedReceiptNumbers(String last, String next) {
  final a = _trailingDigits.firstMatch(last.trim());
  final b = _trailingDigits.firstMatch(next.trim());
  if (a == null || b == null) return 0;
  final prefixA = last.trim().substring(0, a.start);
  final prefixB = next.trim().substring(0, b.start);
  if (prefixA != prefixB) return 0;
  final gap = int.parse(b.group(1)!) - int.parse(a.group(1)!) - 1;
  return gap > 0 ? gap : 0;
}
