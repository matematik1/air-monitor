import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Database key in OS secure storage: Android Keystore-backed encryption,
/// Windows Credential Manager + AES-GCM file (flutter_secure_storage).
final class SecureDatabaseKeyStore implements DatabaseKeyStore {
  SecureDatabaseKeyStore([FlutterSecureStorage? storage])
      : _storage = storage ??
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
  Future<void> delete() => _storage.delete(key: _entry);
}
