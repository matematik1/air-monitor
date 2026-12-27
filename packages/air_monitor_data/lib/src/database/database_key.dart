import 'dart:math';

/// 256-bit random key for the local database. Generated on the device and
/// kept only in OS secure storage (Android Keystore / Windows DPAPI); never synced, logged or sent anywhere.
final class DatabaseKey {
  DatabaseKey._(this.hex);

  static final RegExp _hexPattern = RegExp(r'^[0-9a-f]{64}$');

  /// Creates a fresh key from a cryptographically secure RNG.
  factory DatabaseKey.generate([Random? random]) {
    final rng = random ?? Random.secure();
    final buffer = StringBuffer();
    for (var i = 0; i < 32; i++) {
      buffer.write(rng.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return DatabaseKey._(buffer.toString());
  }

  /// Restores a key read from secure storage.
  factory DatabaseKey.fromHex(String hex) {
    final normalized = hex.trim().toLowerCase();
    if (!_hexPattern.hasMatch(normalized)) {
      throw const FormatException('Database key must be 64 hex characters');
    }
    return DatabaseKey._(normalized);
  }

  /// Lower-case hex of the 32 key bytes. Only pass to secure storage or the
  /// database `PRAGMA hexkey`.
  final String hex;

  @override
  bool operator ==(Object other) => other is DatabaseKey && other.hex == hex;

  @override
  int get hashCode => hex.hashCode;

  /// Redacted so the key never ends up in logs or crash reports.
  @override
  String toString() => 'DatabaseKey(<redacted>)';
}

/// Platform secure storage for the database key (implemented in the app).
abstract interface class DatabaseKeyStore {
  Future<DatabaseKey?> read();
  Future<void> write(DatabaseKey key);

  /// Makes room for a new key but keeps the old one under [label]: with it
  /// the database that was set aside may still be rescued.
  Future<void> setAside(String label);
}

/// The database file exists but its key is gone (e.g. OS storage was
/// cleared). The data cannot be decrypted; the app must ask the user before
/// resetting local data. Never silently create a new key over the old file.
final class DatabaseKeyMissing implements Exception {
  const DatabaseKeyMissing();

  @override
  String toString() => 'DatabaseKeyMissing';
}

/// Returns the stored key, or creates and stores one for a new database.
Future<DatabaseKey> obtainDatabaseKey(DatabaseKeyStore store, {required bool databaseExists}) async {
  final existing = await store.read();
  if (existing != null) return existing;
  if (databaseExists) throw const DatabaseKeyMissing();
  final key = DatabaseKey.generate();
  await store.write(key);
  final check = await store.read();
  if (check != key) {
    throw StateError('Secure storage did not persist the database key');
  }
  return key;
}
