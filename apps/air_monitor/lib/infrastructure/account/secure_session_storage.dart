import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _secure = FlutterSecureStorage(aOptions: AndroidOptions(resetOnError: false));

/// Keeps the Supabase session in OS secure storage instead of plain
/// preferences (threat T1).
final class SecureSessionStorage extends LocalStorage {
  const SecureSessionStorage();

  static const _key = 'air_monitor.session.v1';

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() => _secure.containsKey(key: _key);

  @override
  Future<String?> accessToken() => _secure.read(key: _key);

  @override
  Future<void> removePersistedSession() => _secure.delete(key: _key);

  @override
  Future<void> persistSession(String persistSessionString) => _secure.write(key: _key, value: persistSessionString);
}

/// Holds the one-time PKCE verifier during sign-in.
final class SecurePkceStorage extends GotrueAsyncStorage {
  const SecurePkceStorage();

  @override
  Future<String?> getItem({required String key}) => _secure.read(key: 'air_monitor.pkce.$key');

  @override
  Future<void> removeItem({required String key}) => _secure.delete(key: 'air_monitor.pkce.$key');

  @override
  Future<void> setItem({required String key, required String value}) =>
      _secure.write(key: 'air_monitor.pkce.$key', value: value);
}
