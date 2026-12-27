import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/enums.dart';
import 'sync_queue_repository.dart';

final class NotificationSettings {
  const NotificationSettings({
    this.system = true,
    this.telegram = false,
    this.email = false,
    this.quietFromMinute,
    this.quietToMinute,
  });

  final bool system;
  final bool telegram;
  final bool email;

  /// Minutes after local midnight.
  final int? quietFromMinute;
  final int? quietToMinute;

  bool get hasQuietHours => quietFromMinute != null && quietToMinute != null && quietFromMinute != quietToMinute;

  /// Whether [local] falls into quiet hours, including ranges over midnight.
  bool isQuietAt(DateTime local) {
    if (!hasQuietHours) return false;
    final minute = local.hour * 60 + local.minute;
    final from = quietFromMinute!;
    final to = quietToMinute!;
    return from < to ? minute >= from && minute < to : minute >= from || minute < to;
  }

  /// Local time when quiet hours end; [local] must be inside them.
  DateTime quietEnd(DateTime local) {
    final to = quietToMinute!;
    final today = DateTime(local.year, local.month, local.day, to ~/ 60, to % 60);
    return today.isAfter(local) ? today : DateTime(local.year, local.month, local.day + 1, to ~/ 60, to % 60);
  }

  NotificationSettings copyWith({
    bool? system,
    bool? telegram,
    bool? email,
    (int, int)? quietHours,
    bool clearQuietHours = false,
  }) => NotificationSettings(
    system: system ?? this.system,
    telegram: telegram ?? this.telegram,
    email: email ?? this.email,
    quietFromMinute: clearQuietHours ? null : quietHours?.$1 ?? quietFromMinute,
    quietToMinute: clearQuietHours ? null : quietHours?.$2 ?? quietToMinute,
  );
}

final class PreferencesRepository {
  PreferencesRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  Future<NotificationSettings> notifications(String profileId) async =>
      _map(await (_db.select(_db.notificationPrefs)..where((p) => p.profileId.equals(profileId))).getSingleOrNull());

  Stream<NotificationSettings> watchNotifications(String profileId) =>
      (_db.select(_db.notificationPrefs)..where((p) => p.profileId.equals(profileId))).watchSingleOrNull().map(_map);

  Future<void> saveNotifications(String profileId, NotificationSettings settings) async {
    for (final minute in [settings.quietFromMinute, settings.quietToMinute]) {
      if (minute != null && (minute < 0 || minute >= 24 * 60)) throw ArgumentError.value(minute, 'quiet hours');
    }
    final previous = await (_db.select(
      _db.notificationPrefs,
    )..where((p) => p.profileId.equals(profileId))).getSingleOrNull();
    await _db
        .into(_db.notificationPrefs)
        .insertOnConflictUpdate(
          NotificationPrefsCompanion.insert(
            profileId: profileId,
            systemEnabled: Value(settings.system),
            telegramEnabled: Value(settings.telegram),
            emailEnabled: Value(settings.email),
            quietFromMinute: Value(settings.quietFromMinute),
            quietToMinute: Value(settings.quietToMinute),
            updatedAt: SyncQueueRepository.following(_clock(), previous?.updatedAt),
          ),
        );
    await SyncQueueRepository(_db, clock: _clock).changed(SyncEntity.preferences, profileId, profileId);
  }

  static NotificationSettings _map(NotificationPrefsRow? row) => row == null
      ? const NotificationSettings()
      : NotificationSettings(
          system: row.systemEnabled,
          telegram: row.telegramEnabled,
          email: row.emailEnabled,
          quietFromMinute: row.quietFromMinute,
          quietToMinute: row.quietToMinute,
        );
}
