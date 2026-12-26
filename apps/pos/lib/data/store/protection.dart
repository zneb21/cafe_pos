import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;

import '../problem_log.dart';
import 'key_guard.dart';

/// A recovery code that does not open what it was tried on.
class WrongCode implements Exception {
  const WrongCode();
}

/// The database is encrypted and this device no longer has its key. The
/// recovery code brings it back: [Protection.recoverKey], then open again.
class StoreLocked implements Exception {
  StoreLocked(this.protection);
  final Protection protection;
}

/// The café's key, and the recovery code that can always bring it back.
///
/// The key is random and made on this device. It encrypts backups and, on
/// Windows, the database. A copy of it locked with the owner's recovery
/// code is kept beside it and inside every backup, so the code alone is
/// enough to open a backup anywhere or to get in when the key is lost.
class Protection {
  Protection._(this._folder, this._guard, this._root, this._wrapped);

  /// A key that lives only in memory, for tests.
  factory Protection.inMemory() =>
      Protection._(null, const PrivateFolderGuard(), _random(32), null);

  static Future<Protection> load(Directory folder, {KeyGuard? guard}) async {
    final g = guard ?? KeyGuard.forThisDevice();
    final wrappedFile = File(p.join(folder.path, _wrappedName));
    Map<String, Object?>? wrapped;
    if (await wrappedFile.exists()) {
      try {
        wrapped =
            jsonDecode(await wrappedFile.readAsString())
                as Map<String, Object?>;
      } catch (e, s) {
        ProblemLog.add(e, s);
      }
    }
    final keyFile = File(p.join(folder.path, _keyName));
    Uint8List? root;
    if (await keyFile.exists()) {
      try {
        root = g.unprotect(await keyFile.readAsBytes());
        if (root.length != 32) root = null;
      } catch (e, s) {
        ProblemLog.add(e, s);
      }
    }
    return Protection._(folder, g, root, wrapped);
  }

  static const _keyName = 'cafe_nahum.key';
  static const _wrappedName = 'cafe_nahum.recovery';

  final Directory? _folder;
  final KeyGuard _guard;
  Uint8List? _root;
  Map<String, Object?>? _wrapped;

  static final _cipher = Chacha20.poly1305Aead();

  bool get hasKey => _root != null;

  /// Whether the owner has a recovery code.
  bool get hasCode => _wrapped != null;

  bool get encryptsDatabase => _guard.encryptsDatabase;

  /// Makes this device's key. One that could not be read is set aside,
  /// never overwritten.
  Future<void> createKey() async {
    final file = File(p.join(_folder!.path, _keyName));
    if (await file.exists()) {
      final n = DateTime.now().millisecondsSinceEpoch;
      await file.rename('${file.path}.unreadable-$n');
    }
    final wrapped = File(p.join(_folder.path, _wrappedName));
    if (await wrapped.exists()) {
      final n = DateTime.now().millisecondsSinceEpoch;
      await wrapped.rename('${wrapped.path}.old-$n');
    }
    _wrapped = null;
    await _saveKey(_random(32));
  }

  Future<void> _saveKey(Uint8List root) async {
    final folder = _folder;
    if (folder != null) {
      await _replace(File(p.join(folder.path, _keyName)), _guard.protect(root));
    }
    _root = root;
  }

  /// Writes beside the old file, then swaps, so a crash never leaves half.
  static Future<void> _replace(File file, List<int> bytes) async {
    final next = File('${file.path}.new');
    await next.writeAsBytes(bytes, flush: true);
    await next.rename(file.path);
  }

  // ------------------------------------------------------- recovery code

  /// A new code to write down. It does nothing until [useCode].
  static String newCode({Random? random}) {
    final r = random ?? Random.secure();
    final chars = [for (var i = 0; i < 20; i++) _alphabet[r.nextInt(32)]];
    return [
      for (var i = 0; i < 20; i += 4) chars.sublist(i, i + 4).join(),
    ].join('-');
  }

  // No I, L, O or U: they are misread in handwriting.
  static const _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

  /// Forgives lower case, spaces, and O for 0 or I and L for 1.
  static String normalized(String code) => code
      .toUpperCase()
      .replaceAll('O', '0')
      .replaceAll(RegExp('[IL]'), '1')
      .replaceAll(RegExp('[^0-9A-Z]'), '');

  /// Makes [code] the recovery code from now on.
  Future<void> useCode(String code) async {
    final wrapped = await _wrap(_root!, code);
    final folder = _folder;
    if (folder != null) {
      await _replace(
        File(p.join(folder.path, _wrappedName)),
        utf8.encode(jsonEncode(wrapped)),
      );
    }
    _wrapped = wrapped;
  }

  Future<bool> isCode(String code) async {
    final wrapped = _wrapped;
    if (wrapped == null) return false;
    try {
      await _unwrap(wrapped, code);
      return true;
    } on WrongCode {
      return false;
    }
  }

  /// Brings back a lost key with the recovery code.
  Future<void> recoverKey(String code) async {
    final wrapped = _wrapped;
    if (wrapped == null) throw const WrongCode();
    await _saveKey(await _unwrap(wrapped, code));
  }

  static Future<Map<String, Object?>> _wrap(Uint8List root, String code) async {
    final salt = _random(16);
    final box = await _cipher.encrypt(
      root,
      secretKey: SecretKey(await _codeKey(code, salt)),
    );
    return {
      'salt': base64Encode(salt),
      'key': base64Encode(box.concatenation()),
    };
  }

  static Future<Uint8List> _unwrap(
    Map<String, Object?> wrapped,
    String code,
  ) async {
    try {
      final salt = base64Decode(wrapped['salt']! as String);
      return Uint8List.fromList(
        await _cipher.decrypt(
          _box(base64Decode(wrapped['key']! as String)),
          secretKey: SecretKey(await _codeKey(code, salt)),
        ),
      );
    } on SecretBoxAuthenticationError {
      throw const WrongCode();
    }
  }

  // The code is 100 random bits, so it needs no slow hashing.
  static Future<List<int>> _codeKey(String code, List<int> salt) =>
      _derive(utf8.encode(normalized(code)), 'recovery code', salt);

  // ---------------------------------------------------------- the database

  /// The database's key as SQLite wants it.
  Future<String> databaseKey() async {
    final key = await _derive(_root!, 'database');
    return key.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  // ------------------------------------------------------------- backups

  /// Locks a backup. The result can be opened on this device, or anywhere
  /// with the recovery code that is current now.
  Future<({Map<String, Object?> lock, Uint8List data})> seal(
    Uint8List bytes,
  ) async {
    final key = await _derive(_root!, 'backup');
    return (
      lock: await currentLock(),
      data: await _run(bytes.length, () => _encrypt(bytes, key)),
    );
  }

  Future<Map<String, Object?>> currentLock() async => {
    'keyId': await _id(_root!),
    ..._wrapped!,
  };

  Future<bool> canOpen(Map<String, Object?> lock) async =>
      _root != null && lock['keyId'] == await _id(_root!);

  /// Opens what [seal] made. Throws [WrongCode] if it needs a code and
  /// [code] is missing or is not the one.
  Future<Uint8List> open(
    Map<String, Object?> lock,
    Uint8List data, {
    String? code,
  }) async {
    final Uint8List root;
    if (await canOpen(lock)) {
      root = _root!;
    } else if (code == null) {
      throw const WrongCode();
    } else {
      root = await _unwrap(lock, code);
    }
    final key = await _derive(root, 'backup');
    return _run(data.length, () => _decrypt(data, key));
  }

  // -------------------------------------------------------------- helpers

  /// Big files are worked on away from the screen, so it never freezes.
  /// Browsers have no such place.
  static Future<Uint8List> _run(int size, Future<Uint8List> Function() work) =>
      !kIsWeb && size > 512 * 1024 ? Isolate.run(work) : work();

  static Future<Uint8List> _encrypt(Uint8List bytes, List<int> key) async =>
      (await _cipher.encrypt(bytes, secretKey: SecretKey(key))).concatenation();

  static Future<Uint8List> _decrypt(Uint8List data, List<int> key) async =>
      Uint8List.fromList(
        await _cipher.decrypt(_box(data), secretKey: SecretKey(key)),
      );

  static SecretBox _box(Uint8List data) => SecretBox.fromConcatenation(
    data,
    nonceLength: _cipher.nonceLength,
    macLength: _cipher.macAlgorithm.macLength,
  );

  static Future<List<int>> _derive(
    List<int> secret,
    String purpose, [
    List<int> salt = const [],
  ]) async => (await Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(
    secretKey: SecretKey(secret),
    nonce: salt.isEmpty ? utf8.encode('cafe-nahum') : salt,
    info: utf8.encode(purpose),
  )).extractBytes();

  static Future<String> _id(Uint8List root) async =>
      base64Encode((await _derive(root, 'id')).take(9).toList());

  static Uint8List _random(int length) {
    final r = Random.secure();
    return Uint8List.fromList([
      for (var i = 0; i < length; i++) r.nextInt(256),
    ]);
  }
}
