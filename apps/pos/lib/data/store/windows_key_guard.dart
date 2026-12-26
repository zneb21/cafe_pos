import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'key_guard.dart';

KeyGuard keyGuardForThisDevice() =>
    Platform.isWindows ? const WindowsKeyGuard() : const PrivateFolderGuard();

final class _Blob extends Struct {
  @Uint32()
  external int size;
  external Pointer<Uint8> data;
}

typedef _CryptC =
    Int32 Function(
      Pointer<_Blob>,
      Pointer<Void>,
      Pointer<Void>,
      Pointer<Void>,
      Pointer<Void>,
      Uint32,
      Pointer<_Blob>,
    );
typedef _Crypt =
    int Function(
      Pointer<_Blob>,
      Pointer<Void>,
      Pointer<Void>,
      Pointer<Void>,
      Pointer<Void>,
      int,
      Pointer<_Blob>,
    );

/// Windows: the key is locked to the signed-in Windows account (DPAPI), so
/// copied files cannot be opened elsewhere.
class WindowsKeyGuard extends KeyGuard {
  const WindowsKeyGuard();

  @override
  bool get encryptsDatabase => true;

  @override
  Uint8List protect(Uint8List key) => _call('CryptProtectData', key);

  @override
  Uint8List unprotect(Uint8List guarded) =>
      _call('CryptUnprotectData', guarded);

  static Uint8List _call(String name, Uint8List input) {
    final crypt = DynamicLibrary.open(
      'crypt32.dll',
    ).lookupFunction<_CryptC, _Crypt>(name);
    final free = DynamicLibrary.open('kernel32.dll')
        .lookupFunction<
          Pointer<Void> Function(Pointer<Void>),
          Pointer<Void> Function(Pointer<Void>)
        >('LocalFree');
    return using((arena) {
      final data = arena<Uint8>(input.length);
      data.asTypedList(input.length).setAll(0, input);
      final from = arena<_Blob>();
      from.ref
        ..size = input.length
        ..data = data;
      final to = arena<_Blob>();
      // 1: never show a Windows prompt.
      final ok = crypt(from, nullptr, nullptr, nullptr, nullptr, 1, to);
      if (ok == 0) throw const FileSystemException('Windows refused the key');
      try {
        return Uint8List.fromList(to.ref.data.asTypedList(to.ref.size));
      } finally {
        free(to.ref.data.cast());
      }
    });
  }
}
