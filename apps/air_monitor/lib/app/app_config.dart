/// Build-time configuration passed with `--dart-define` /
/// `--dart-define-from-file`. Only public values belong here (see
/// `.env.example`); secrets never reach the client.
abstract final class AppConfig {
  /// Enables the synthetic `FakeProvider` (dev/demo builds only).
  static const bool allowDemo = bool.fromEnvironment('AIR_MONITOR_ALLOW_DEMO');

  /// Our price Worker (services/price-worker). Empty: no automatic source.
  static const String pricesUrl = String.fromEnvironment('AIR_MONITOR_PRICES_URL');

  /// Supabase project and its publishable key. Both are public by design;
  /// every table is protected by row level security.
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://aozjlarzbohjrvgnhgyh.supabase.co',
  );
  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable__m_LJ331CyG6OCfO2rZwzQ_CLL8pz4w',
  );

  /// Telegram bot user name without `@`. Empty: the channel is hidden.
  static const String telegramBot = String.fromEnvironment('TELEGRAM_BOT_USERNAME');

  static const String version = '1.0.0';
}
