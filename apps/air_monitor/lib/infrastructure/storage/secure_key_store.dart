import 'dart:convert';
import 'dart:io';

import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

import 'windows_protection.dart';

/// The key store of this system.
DatabaseKeyStore databaseKeyStore() {
  final shared = SecureDatabaseKeyStore();
  return Platform.isWindows ? WindowsKeyFile(shared) : shared;
}

/// Database key in the storage the session uses too: Android Keystore-backed
/// encryption, on Windows one DPAPI-protected file for all entries.
final class SecureDatabaseKeyStore implements DatabaseKeyStore {
  SecureDatabaseKeyStore([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            // Never wipe silently: a lost key must surface as
            // DatabaseKeyMissing so the user decides about a reset.
            aOptions: AndroidOptions(resetOnError: false),
          );

  static const String _entry = 'air_monitor.database_key.v1';

  final FlutterSecureStorage _storage;

  @override
  Future<DatabaseKey?> read() async {
    final value = await _storage.read(key: _entry);
    return value == null ? null : DatabaseKey.fromHex(value);
  }

  @override
  Future<void> write(DatabaseKey key) => _storage.write(key: _entry, value: key.hex);

  @override
  Future<void> setAside(String label) async {
    final old = await _storage.read(key: _entry);
    if (old != null) await _storage.write(key: '$_entry.$label', value: old);
    await _storage.delete(key: _entry);
  }
}

/// The key in a file of its own, written once. The shared file of
/// [SecureDatabaseKeyStore] is rewritten with every renewed session, and a
/// power cut at that moment would take the whole database with it.
final class WindowsKeyFile implements DatabaseKeyStore {
  WindowsKeyFile(this._shared, {this._directory});

  /// Where earlier versions kept the key; stays as a second copy.
  final DatabaseKeyStore _shared;
  final Directory? _directory;

  Future<File> _file() async {
    final dir = _directory ?? await getApplicationSupportDirectory();
    return File('${dir.path}${Platform.pathSeparator}air_monitor.key');
  }

  @override
  Future<DatabaseKey?> read() async {
    final file = await _file();
    if (await file.exists()) {
      try {
        return DatabaseKey.fromHex(utf8.decode(WindowsProtection.unprotect(await file.readAsBytes())));
      } on Exception {
        // Damaged or from another Windows user; the second copy may do.
      }
    }
    final key = await _shared.read();
    if (key != null) {
      try {
        await _save(key);
      } on Exception {
        // A full disk must not lock the user out; the next start tries again.
      }
    }
    return key;
  }

  @override
  Future<void> write(DatabaseKey key) async {
    await _save(key);
    await _shared.write(key);
  }

  Future<void> _save(DatabaseKey key) async {
    final file = await _file();
    final fresh = File('${file.path}.new');
    await fresh.writeAsBytes(WindowsProtection.protect(utf8.encode(key.hex)), flush: true);
    await fresh.rename(file.path);
  }

  @override
  Future<void> setAside(String label) async {
    final file = await _file();
    if (await file.exists()) await file.rename('${file.path}.$label');
    await _shared.setAside(label);
  }
}
