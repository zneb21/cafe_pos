import 'dart:typed_data';

import 'windows_key_guard.dart'
    if (dart.library.js_interop) 'browser_key_guard.dart';

/// Keeps the café's key on the device so other people cannot read it.
abstract class KeyGuard {
  const KeyGuard();

  factory KeyGuard.forThisDevice() => keyGuardForThisDevice();

  /// Whether the database file is encrypted with the key on this kind of
  /// device.
  bool get encryptsDatabase;

  Uint8List protect(Uint8List key);

  /// Throws if this device or account cannot open it.
  Uint8List unprotect(Uint8List guarded);
}

/// Phones, tablets and browsers: the app's folder is already closed to other apps
/// and encrypted by the system, so the key is kept there as it is. The
/// database is left as SQLite writes it until encrypting it has been tried
/// on real devices.
class PrivateFolderGuard extends KeyGuard {
  const PrivateFolderGuard();

  @override
  bool get encryptsDatabase => false;

  @override
  Uint8List protect(Uint8List key) => key;

  @override
  Uint8List unprotect(Uint8List guarded) => guarded;
}
