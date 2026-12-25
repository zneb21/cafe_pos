import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

enum StaffRole {
  owner('Owner'),
  manager('Manager'),
  cashier('Cashier'),
  barista('Barista');

  const StaffRole(this.label);
  final String label;

  /// The Money screen and cash movements.
  bool get canSeeMoney => this == owner || this == manager;

  /// Closing and reopening the day.
  bool get canCloseDay => this == owner || this == manager;

  /// Adding staff, changing roles and resetting PINs.
  bool get canManageStaff => this == owner;

  /// Changing the menu, prices and add-ons.
  bool get canEditMenu => this == owner || this == manager;

  /// Waste, counts and batches; costs only with [canSeeMoney].
  bool get canUseStock => this != cashier;

  /// Letting a customer charge to an account, setting their limit, giving
  /// up on a debt, and removing a customer.
  bool get canManageAccounts => this == owner || this == manager;

  /// Reports and expenses.
  bool get canSeeReports => this == owner || this == manager;

  /// Café details, VAT, payment QR codes, backups and restoring.
  bool get canChangeSettings => this == owner;
}

final class StaffMember {
  const StaffMember({
    required this.id,
    required this.name,
    required this.role,
    this.active = true,
  });

  final String id;
  final String name;
  final StaffRole role;

  /// Former staff stay on old sales and hours.
  final bool active;
}

/// The register's password has this many digits, so it can open by itself
/// at the last one.
const pinLength = 4;

bool isValidPin(String pin) => RegExp(r'^\d{4}$').hasMatch(pin);

/// How long to wait after the [wrong]th wrong PIN in a row. The first
/// four are free: everyone mistypes.
Duration pinWait(int wrong) => switch (wrong) {
  < 5 => Duration.zero,
  5 => const Duration(seconds: 30),
  6 => const Duration(minutes: 1),
  7 => const Duration(minutes: 2),
  8 => const Duration(minutes: 5),
  _ => const Duration(minutes: 15),
};

/// A PIN kept as a salted PBKDF2-HMAC-SHA256 hash, never as the digits.
final class PinHash {
  const PinHash({required this.salt, required this.hash});

  /// Hashes [pin] with a new random salt.
  factory PinHash.create(String pin, {Random? random}) {
    if (!isValidPin(pin)) throw ArgumentError('A PIN is 4 digits');
    final r = random ?? Random.secure();
    final salt = Uint8List.fromList([
      for (var i = 0; i < 16; i++) r.nextInt(256),
    ]);
    return PinHash(salt: _hex(salt), hash: _hex(_derive(pin, salt)));
  }

  /// For someone who is only on the time clock: no PIN opens it.
  static const none = PinHash(salt: '', hash: '');

  final String salt;
  final String hash;

  static const iterations = 20000;

  bool matches(String pin) {
    if (!isValidPin(pin)) return false;
    final derived = _hex(_derive(pin, _unhex(salt)));
    // Compare every character so timing does not hint at the PIN.
    if (derived.length != hash.length) return false;
    var diff = 0;
    for (var i = 0; i < derived.length; i++) {
      diff |= derived.codeUnitAt(i) ^ hash.codeUnitAt(i);
    }
    return diff == 0;
  }

  static List<int> _derive(String pin, List<int> salt) {
    final hmac = Hmac(sha256, pin.codeUnits);
    var u = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
    final out = List<int>.of(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < out.length; j++) {
        out[j] ^= u[j];
      }
    }
    return out;
  }

  static String _hex(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  static List<int> _unhex(String hex) => [
    for (var i = 0; i < hex.length; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16),
  ];
}
