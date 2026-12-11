import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

void main() {
  const day = BusinessDay();

  test('a 1 AM sale belongs to the previous business day', () {
    expect(day.dateOf(DateTime(2026, 12, 12, 1, 30)), DateTime(2026, 12, 11));
  });

  test('sales from the cutoff onward belong to the same day', () {
    expect(day.dateOf(DateTime(2026, 12, 12, 5)), DateTime(2026, 12, 12));
    expect(day.dateOf(DateTime(2026, 12, 12, 23, 59)), DateTime(2026, 12, 12));
  });

  test('handles month and year boundaries', () {
    expect(day.dateOf(DateTime(2027, 1, 1, 0, 10)), DateTime(2026, 12, 31));
    expect(day.dateOf(DateTime(2026, 3, 1, 2)), DateTime(2026, 2, 28));
  });

  test('start, end and contains follow the cutoff', () {
    final date = DateTime(2026, 12, 11);
    expect(day.startOf(date), DateTime(2026, 12, 11, 5));
    expect(day.endOf(date), DateTime(2026, 12, 12, 5));
    expect(day.contains(date, DateTime(2026, 12, 12, 1, 59)), isTrue);
    expect(day.contains(date, DateTime(2026, 12, 12, 5)), isFalse);
    expect(day.contains(date, DateTime(2026, 12, 11, 4, 59)), isFalse);
  });

  test('a custom cutoff is respected', () {
    const early = BusinessDay(cutoffHour: 3);
    expect(early.dateOf(DateTime(2026, 12, 12, 3)), DateTime(2026, 12, 12));
    expect(early.dateOf(DateTime(2026, 12, 12, 2, 59)), DateTime(2026, 12, 11));
  });
}
