import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

final class _Blob extends Struct {
  @Uint32()
  external int size;

  external Pointer<Uint8> data;
}

typedef _CryptNative =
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
    int Function(Pointer<_Blob>, Pointer<Void>, Pointer<Void>, Pointer<Void>, Pointer<Void>, int, Pointer<_Blob>);

/// Windows data protection (DPAPI): only the same Windows user on the same
/// computer can read what [protect] returns.
abstract final class WindowsProtection {
  static const int _noUi = 0x1; // CRYPTPROTECT_UI_FORBIDDEN

  static Uint8List protect(Uint8List data) => _run('CryptProtectData', data);

  static Uint8List unprotect(Uint8List data) => _run('CryptUnprotectData', data);

  static Uint8List _run(String name, Uint8List data) {
    final crypt = DynamicLibrary.open('crypt32.dll').lookupFunction<_CryptNative, _Crypt>(name);
    final free = DynamicLibrary.open(
      'kernel32.dll',
    ).lookupFunction<Pointer<Void> Function(Pointer<Void>), Pointer<Void> Function(Pointer<Void>)>('LocalFree');
    final input = calloc<_Blob>();
    final output = calloc<_Blob>();
    final bytes = calloc<Uint8>(data.length);
    try {
      bytes.asTypedList(data.length).setAll(0, data);
      input.ref
        ..size = data.length
        ..data = bytes;
      if (crypt(input, nullptr, nullptr, nullptr, nullptr, _noUi, output) == 0) {
        throw const FileSystemException('Windows data protection failed');
      }
      final result = Uint8List.fromList(output.ref.data.asTypedList(output.ref.size));
      output.ref.data.asTypedList(output.ref.size).fillRange(0, output.ref.size, 0);
      free(output.ref.data.cast());
      return result;
    } finally {
      bytes.asTypedList(data.length).fillRange(0, data.length, 0);
      calloc
        ..free(bytes)
        ..free(input)
        ..free(output);
    }
  }
}
