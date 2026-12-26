/// Build-time configuration passed with `--dart-define` /
/// `--dart-define-from-file`. Only public values belong here (see
/// `.env.example`); secrets never reach the client.
abstract final class AppConfig {
  /// Enables the synthetic `FakeProvider` (dev/demo builds only).
  static const bool allowDemo = bool.fromEnvironment('AIR_MONITOR_ALLOW_DEMO');
}
