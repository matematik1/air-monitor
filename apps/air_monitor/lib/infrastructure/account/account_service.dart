import 'dart:async';
import 'dart:io';

import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app_config.dart';
import 'loopback_receiver.dart';
import 'secure_session_storage.dart';

enum SignInResult { success, cancelled, failed, confirmEmail }

/// Supabase Auth plus the cloud mirror. The app works fully without it.
class AccountService {
  AccountService._(this._client);

  final SupabaseClient _client;

  static const String androidCallback = 'airmonitor://login-callback';

  /// Returns `null` when the build has no cloud configuration or it cannot
  /// start; the app then stays in guest mode.
  static Future<AccountService?> start() async {
    if (AppConfig.supabaseUrl.isEmpty || AppConfig.supabasePublishableKey.isEmpty) return null;
    try {
      final supabase = await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.supabasePublishableKey,
        debug: false,
        authOptions: FlutterAuthClientOptions(
          localStorage: const SecureSessionStorage(),
          pkceAsyncStorage: const SecurePkceStorage(),
          // Windows receives the answer on a loopback address instead.
          detectSessionInUri: Platform.isAndroid,
          detectSessionInUriPredicate: isSignInAnswer,
        ),
      );
      return AccountService._(supabase.client);
    } on Object {
      return null;
    }
  }

  /// Any app or web page can open our address. Ready-made tokens in it would
  /// sign the user in to a stranger's account, so only a one-time code counts:
  /// it is worthless without the secret this device kept when it asked.
  @visibleForTesting
  static bool isSignInAnswer(Uri uri) {
    final own = Uri.parse(androidCallback);
    final path = uri.path.isEmpty || uri.path == '/';
    if (uri.scheme != own.scheme || uri.host != own.host || !path || uri.hasFragment && uri.fragment.contains('=')) {
      return false;
    }
    final names = uri.queryParameters.keys;
    return names.contains('code') && !names.any((n) => n.endsWith('_token'));
  }

  User? get user => _client.auth.currentUser;
  String? get userId => user?.id;
  String get email => user?.email ?? '';
  SupabaseClient get client => _client;

  /// Emits the user id after sign-in and `null` after sign-out.
  Stream<String?> get changes => _client.auth.onAuthStateChange
      .map((s) => s.session?.user.id)
      .handleError((Object _) {}, test: (e) => e is AuthException)
      .distinct();

  Future<SignInResult> signInWithGoogle() async {
    try {
      if (Platform.isAndroid) {
        final opened = await _client.auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: androidCallback,
          authScreenLaunchMode: LaunchMode.externalApplication,
        );
        // The session arrives later through the deep link and [changes].
        return opened ? SignInResult.success : SignInResult.failed;
      }
      final receiver = await LoopbackReceiver.bind();
      try {
        final response = await _client.auth.getOAuthSignInUrl(
          provider: OAuthProvider.google,
          redirectTo: LoopbackReceiver.redirectUrl,
        );
        final opened = await launchUrl(Uri.parse(response.url), mode: LaunchMode.externalApplication);
        if (!opened) return SignInResult.failed;
        final code = await receiver.waitForCode();
        if (code == null) return SignInResult.cancelled;
        await _client.auth.exchangeCodeForSession(code);
        return SignInResult.success;
      } finally {
        await receiver.close();
      }
    } on AuthException {
      return SignInResult.failed;
    } on IOException {
      return SignInResult.failed;
    }
  }

  Future<SignInResult> signInWithEmail(String email, String password, {required bool create}) async {
    try {
      if (create) {
        final response = await _client.auth.signUp(email: email, password: password);
        return response.session == null ? SignInResult.confirmEmail : SignInResult.success;
      }
      await _client.auth.signInWithPassword(email: email, password: password);
      return SignInResult.success;
    } on AuthException {
      return SignInResult.failed;
    } on Exception {
      return SignInResult.failed;
    }
  }

  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on Exception {
      // Offline: the local session is removed anyway.
      await const SecureSessionStorage().removePersistedSession();
    }
  }

  /// Deletes the account and all cloud rows. Returns false on failure.
  Future<bool> deleteAccount() async {
    try {
      await _client.rpc<void>('delete_my_account');
      await signOut();
      return true;
    } on Exception {
      return false;
    }
  }

  @visibleForTesting
  static AccountService forClient(SupabaseClient client) => AccountService._(client);
}

/// [CloudGateway] on Supabase tables and functions. Ownership is enforced by
/// the database, not here.
final class SupabaseGateway implements CloudGateway {
  SupabaseGateway(this._client, {required this.userId});

  final SupabaseClient _client;

  /// Whose data is being synced. The session may change in the middle of a
  /// sync; one person's records must never reach another's account.
  final String userId;

  static const int _page = 500;

  @override
  Future<void> push(SyncEntity entity, SyncRecord r) => _call(
    () => switch (entity) {
      SyncEntity.watch => _client.rpc<void>(
        'push_watch',
        params: {'p_id': r.id, 'p_data': r.data, 'p_updated_at': r.updatedAt.toIso8601String(), 'p_deleted': false},
      ),
      SyncEntity.observation => _client.rpc<void>(
        'push_observation',
        params: {
          'p_id': r.id,
          'p_watch_id': r.parentId,
          'p_data': r.data,
          'p_observed_at': r.updatedAt.toIso8601String(),
          'p_pinned_at': r.pinnedAt?.toIso8601String(),
        },
      ),
      SyncEntity.preferences => _client.rpc<void>(
        'push_preferences',
        params: {'p_data': r.data, 'p_updated_at': r.updatedAt.toIso8601String()},
      ),
    },
  );

  @override
  Future<void> pushDeletion(SyncEntity entity, String id, DateTime changedAt) async {
    if (entity == SyncEntity.preferences) return;
    if (entity == SyncEntity.observation) {
      // As a price of long ago: the server then only releases its pin.
      return _call(
        () => _client.rpc<void>(
          'push_observation',
          params: {
            'p_id': id,
            'p_watch_id': id,
            'p_data': const <String, dynamic>{},
            'p_observed_at': '2000-01-01T00:00:00Z',
            'p_pinned_at': null,
          },
        ),
      );
    }
    await _call(
      () => _client.rpc<void>(
        'push_watch',
        params: {
          'p_id': id,
          'p_data': const <String, dynamic>{},
          'p_updated_at': changedAt.toUtc().toIso8601String(),
          'p_deleted': true,
        },
      ),
    );
  }

  @override
  Future<List<CloudChange>> pull(SyncEntity entity, String? cursor) => _call(() async {
    final table = switch (entity) {
      SyncEntity.watch => 'watches',
      SyncEntity.observation => 'observations',
      SyncEntity.preferences => 'preferences',
    };
    var query = _client.from(table).select();
    if (cursor != null) {
      // Small overlap: a slower transaction may commit an earlier time.
      final from = DateTime.parse(cursor).subtract(const Duration(seconds: 5));
      query = query.gt('synced_at', from.toUtc().toIso8601String());
    }
    final rows = await query.order('synced_at', ascending: true).limit(_page);
    return [
      for (final row in rows)
        CloudChange(
          entity: entity,
          cursor: row['synced_at'] as String,
          deleted: row['deleted_at'] != null,
          record: SyncRecord(
            id: (row['id'] ?? row['owner_id']) as String,
            parentId: row['watch_id'] as String?,
            data: Map<String, dynamic>.from(row['data'] as Map),
            updatedAt: DateTime.parse((row['updated_at'] ?? row['observed_at']) as String).toUtc(),
            pinnedAt: DateTime.tryParse('${row['pinned_at']}')?.toUtc(),
          ),
        ),
    ];
  });

  /// SQLSTATEs about one record: limit reached, invalid value, failed check,
  /// malformed id.
  static const _recordErrors = {'54000', '22023', '23514', '22P02'};

  void _checkUser() {
    if (_client.auth.currentUser?.id != userId) throw const CloudUnavailable('session_changed');
  }

  Future<T> _call<T>(Future<T> Function() action) async {
    _checkUser();
    try {
      final result = await action().timeout(const Duration(seconds: 20));
      _checkUser();
      return result;
    } on CloudUnavailable {
      rethrow;
    } on PostgrestException catch (e) {
      final code = e.code;
      if (_recordErrors.contains(code)) throw CloudRejected(code!);
      throw const CloudUnavailable('cloud_rejected');
    } on AuthException {
      throw const CloudUnavailable('session_expired');
    } on TimeoutException {
      throw const CloudUnavailable();
    } on Exception {
      throw const CloudUnavailable();
    }
  }
}
