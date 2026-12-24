typedef ShiftBreak = ({DateTime start, DateTime? end});

/// One person's time at work, from clocking in to clocking out.
final class Shift {
  Shift({
    required this.id,
    required this.staffId,
    required this.start,
    this.end,
    this.breaks = const [],
  }) {
    if (end != null && end!.isBefore(start)) {
      throw ArgumentError('It ends before it starts');
    }
  }

  final String id;
  final String staffId;
  final DateTime start;

  /// Null while they are still at work.
  final DateTime? end;
  final List<ShiftBreak> breaks;

  bool get isOpen => end == null;
  bool get onBreak => isOpen && breaks.any((b) => b.end == null);

  /// Longer than anyone works: they forgot to clock out.
  bool looksForgotten(DateTime now) =>
      isOpen && now.difference(start) > const Duration(hours: 16);

  /// The times worked, up to [now] if they are still here. Breaks of 20
  /// minutes or less count as work, as the labor code's rules ask (Book
  /// III, Rule I, Section 7).
  List<({DateTime from, DateTime to})> _worked(DateTime now) {
    final last = end ?? now;
    final off = [
      for (final b in breaks)
        if ((b.end ?? last).difference(b.start) > const Duration(minutes: 20))
          (from: b.start, to: b.end ?? last),
    ]..sort((a, b) => a.from.compareTo(b.from));
    final parts = <({DateTime from, DateTime to})>[];
    var from = start;
    for (final b in off) {
      final until = b.from.isBefore(last) ? b.from : last;
      if (until.isAfter(from)) parts.add((from: from, to: until));
      if (b.to.isAfter(from)) from = b.to;
    }
    if (last.isAfter(from)) parts.add((from: from, to: last));
    return parts;
  }

  Duration worked(DateTime now) => _worked(
    now,
  ).fold(Duration.zero, (sum, p) => sum + p.to.difference(p.from));

  /// The part of [worked] between 10 PM and 6 AM, which earns the night
  /// shift differential.
  Duration night(DateTime now) {
    var sum = Duration.zero;
    for (final p in _worked(now)) {
      for (
        var night = DateTime(p.from.year, p.from.month, p.from.day - 1, 22);
        night.isBefore(p.to);
        night = DateTime(night.year, night.month, night.day + 1, 22)
      ) {
        final dawn = DateTime(night.year, night.month, night.day + 1, 6);
        final a = p.from.isAfter(night) ? p.from : night;
        final b = p.to.isBefore(dawn) ? p.to : dawn;
        if (b.isAfter(a)) sum += b.difference(a);
      }
    }
    return sum;
  }

  /// Past eight hours.
  Duration overtime(DateTime now) {
    final extra = worked(now) - const Duration(hours: 8);
    return extra.isNegative ? Duration.zero : extra;
  }
}

/// "7 h 30 min".
String hoursText(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h == 0) return '$m min';
  return m == 0 ? '$h h' : '$h h $m min';
}
