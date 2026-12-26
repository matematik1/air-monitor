/// Stored as enum names (`textEnum`). Never reorder-sensitive; renaming a
/// value requires a migration.
enum ProfileKind {
  /// Local-only profile; never synced.
  guest,

  /// Linked to a Supabase Auth user.
  account,
}

enum WatchStatus { active, paused, expired, error }

enum SyncEntity { watch, observation, preferences }

enum SyncOperation { upsert, delete }

enum NotificationChannel { email, telegram, system }

enum DeliveryStatus {
  pending,
  sent,

  /// Temporary failure; will be retried with backoff.
  failed,

  /// Retry budget exhausted; terminal.
  abandoned,
}
