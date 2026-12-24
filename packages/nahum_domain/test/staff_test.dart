import 'dart:math';

import 'package:nahum_domain/nahum_domain.dart';
import 'package:test/test.dart';

void main() {
  test('PINs are 4 to 6 digits', () {
    for (final ok in ['1234', '00000', '987654']) {
      expect(isValidPin(ok), isTrue, reason: ok);
    }
    for (final bad in ['123', '1234567', '12a4', '', ' 1234']) {
      expect(isValidPin(bad), isFalse, reason: bad);
    }
  });

  test('a PIN hash matches only its PIN and never stores the digits', () {
    final h = PinHash.create('2580');
    expect(h.matches('2580'), isTrue);
    expect(h.matches('2581'), isFalse);
    expect(h.matches('0258'), isFalse);
    expect(h.hash, isNot(contains('2580')));
    expect(h.hash, hasLength(64));
    expect(h.salt, hasLength(32));
  });

  test('the same PIN gets a different hash with each salt', () {
    final a = PinHash.create('1234', random: Random(1));
    final b = PinHash.create('1234', random: Random(2));
    expect(a.hash, isNot(b.hash));
    expect(PinHash(salt: a.salt, hash: a.hash).matches('1234'), isTrue);
  });

  test('only owners and managers handle money and closing', () {
    expect(StaffRole.owner.canSeeMoney, isTrue);
    expect(StaffRole.manager.canCloseDay, isTrue);
    expect(StaffRole.cashier.canSeeMoney, isFalse);
    expect(StaffRole.barista.canCloseDay, isFalse);
    expect(StaffRole.manager.canManageStaff, isFalse);
    expect(StaffRole.owner.canManageStaff, isTrue);
  });

  test('waits grow after five wrong PINs, up to 15 minutes', () {
    expect([
      for (var i = 0; i < 5; i++) pinWait(i),
    ], everyElement(Duration.zero));
    for (var i = 5; i < 9; i++) {
      expect(pinWait(i + 1), greaterThan(pinWait(i)));
    }
    expect(pinWait(100), const Duration(minutes: 15));
  });
}
