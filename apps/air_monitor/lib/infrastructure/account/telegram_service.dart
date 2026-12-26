import 'package:supabase_flutter/supabase_flutter.dart';

import '../notifications/alert_dispatcher.dart';

enum TelegramConfirm { ok, wrong, expired, notStarted, failed }

/// Links the signed-in user's Telegram chat and queues alerts for it. The
/// chat id never reaches the app; the bot token never leaves Telegram.
final class TelegramService implements AlertChannel {
  TelegramService(this._client);

  final SupabaseClient _client;

  Future<bool> isLinked() async {
    try {
      return await _client.rpc<bool>('telegram_status');
    } on Exception {
      return false;
    }
  }

  /// One-time deep link to the bot, or `null` when linking is not possible
  /// right now (bot not set up, too many requests, offline).
  Future<Uri?> begin() async {
    try {
      final answer = await _client.rpc<Map<String, dynamic>>('telegram_begin');
      final bot = answer['bot'];
      final nonce = answer['nonce'];
      if (answer['status'] != 'ok' || bot is! String || nonce is! String) return null;
      if (!RegExp(r'^\w{5,32}$').hasMatch(bot)) return null;
      return Uri.https('t.me', '/$bot', {'start': nonce});
    } on Exception {
      return null;
    }
  }

  Future<(TelegramConfirm, int)> confirm(String code) async {
    try {
      final answer = await _client.rpc<Map<String, dynamic>>('telegram_confirm', params: {'p_code': code});
      return switch (answer['status']) {
        'ok' => (TelegramConfirm.ok, 0),
        'wrong' => (TelegramConfirm.wrong, answer['left'] as int? ?? 0),
        'not_started' => (TelegramConfirm.notStarted, 0),
        _ => (TelegramConfirm.expired, 0),
      };
    } on Exception {
      return (TelegramConfirm.failed, 0);
    }
  }

  Future<bool> unlink() async {
    try {
      await _client.rpc<void>('telegram_unlink');
      return true;
    } on Exception {
      return false;
    }
  }

  @override
  Future<void> send(AlertMessage message) async {
    // The outbox holds alerts of every profile on this device; only those of
    // the signed-in account may go to its chat.
    final user = _client.auth.currentUser?.id;
    if (user == null || user != message.accountId) throw const ChannelFailure('signed_out', permanent: true);
    final String status;
    try {
      status = await _client.rpc<String>(
        'telegram_send',
        params: {'p_key': message.key, 'p_body': '${message.title}\n${message.body}'},
      );
    } on PostgrestException {
      throw const ChannelFailure('telegram_rejected');
    } on Exception {
      throw const ChannelFailure('offline');
    }
    if (status != 'queued') throw ChannelFailure('telegram_$status', permanent: status == 'not_linked');
  }
}
