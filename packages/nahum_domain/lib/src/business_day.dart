/// Café Nahum stays open past midnight (until 2 AM), so a sale at 1 AM
/// belongs to the previous day's books. The business day starts at
/// [cutoffHour] local time.
final class BusinessDay {
  const BusinessDay({this.cutoffHour = 5})
    : assert(cutoffHour >= 0 && cutoffHour < 24);

  final int cutoffHour;

  /// The calendar date (at midnight) whose books [moment] belongs to.
  DateTime dateOf(DateTime moment) {
    final local = moment.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    return local.hour < cutoffHour ? _previousDay(day) : day;
  }

  /// The first instant of the business day for [date].
  DateTime startOf(DateTime date) =>
      DateTime(date.year, date.month, date.day, cutoffHour);

  /// The first instant of the following business day.
  DateTime endOf(DateTime date) =>
      DateTime(date.year, date.month, date.day + 1, cutoffHour);

  bool contains(DateTime date, DateTime moment) {
    final local = moment.toLocal();
    return !local.isBefore(startOf(date)) && local.isBefore(endOf(date));
  }

  // DateTime(y, m, d - 1) handles month and year boundaries, and building
  // from fields (not subtracting 24h) stays correct across DST changes.
  static DateTime _previousDay(DateTime day) =>
      DateTime(day.year, day.month, day.day - 1);
}
