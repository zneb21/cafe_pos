import 'package:nahum_domain/nahum_domain.dart';

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// "2:05 PM"
String formatTime(DateTime t) {
  final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final minute = t.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${t.hour < 12 ? 'AM' : 'PM'}';
}

/// "Fri, Dec 11"
String formatDay(DateTime t) =>
    '${_weekdays[t.weekday - 1]}, ${_months[t.month - 1]} ${t.day}';

/// "December 2026"
String formatMonth(DateTime t) =>
    '${const ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'][t.month - 1]} ${t.year}';

/// "2026-12-11", for file names and spreadsheets.
String fileDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Reads pesos typed by staff ("120", "120.50", "₱1,200"). Null when it
/// is not an amount or is below zero.
Money? parsePesos(String text) {
  final cleaned = text.replaceAll(RegExp(r'[₱,\s]'), '');
  if (cleaned.isEmpty) return null;
  final pesos = double.tryParse(cleaned);
  if (pesos == null || pesos < 0 || pesos.isInfinite || pesos.isNaN) {
    return null;
  }
  return Money((pesos * 100).round());
}

/// A readable id from a name, e.g. "Spanish Latte" → "spanish-latte",
/// with a number added if it is already taken.
String slugId(String name, Iterable<String> taken) {
  final base = name
      .toLowerCase()
      .replaceAll('é', 'e')
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  final root = base.isEmpty ? 'item' : base;
  final used = taken.toSet();
  var id = root;
  for (var n = 2; used.contains(id); n++) {
    id = '$root-$n';
  }
  return id;
}
