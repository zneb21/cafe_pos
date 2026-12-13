import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

void main() {
  test('the next number keeps the prefix and zero padding', () {
    expect(nextReceiptNumber('0123'), '0124');
    expect(nextReceiptNumber('0999'), '1000');
    expect(nextReceiptNumber('99'), '100');
    expect(nextReceiptNumber('A-099'), 'A-100');
    expect(nextReceiptNumber(' 41 '), '42');
    expect(nextReceiptNumber('SI 2026-0045'), 'SI 2026-0046');
  });

  test('no suggestion without a number to count from', () {
    expect(nextReceiptNumber(null), isNull);
    expect(nextReceiptNumber('none'), isNull);
  });

  test('skipped numbers are counted only when comparable', () {
    expect(skippedReceiptNumbers('0123', '0124'), 0);
    expect(skippedReceiptNumbers('0123', '0126'), 2);
    expect(skippedReceiptNumbers('A-10', 'A-12'), 1);
    expect(skippedReceiptNumbers('A-10', 'B-12'), 0);
    expect(skippedReceiptNumbers('0123', '0100'), 0);
    expect(skippedReceiptNumbers('x', '12'), 0);
  });
}
