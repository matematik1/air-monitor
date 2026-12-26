import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:drift/drift.dart';

import 'enums.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Profiles,
    Watches,
    AlertRules,
    PriceObservations,
    ThresholdStates,
    NotificationDeliveries,
    NotificationPrefs,
    ProviderUsage,
    SyncQueue,
    DeviceState,
    Airports,
    ExchangeRateSnapshots,
    ExchangeRates,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Use `openEncryptedExecutor` for real data; tests may pass an
  /// in-memory executor.
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // Steps are append-only and never lose data (AGENTS.md).
    onUpgrade: (m, from, to) async {
      if (from < 2) await _toVersion2(m);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Drift stores the new version after this step, so the step must survive
  /// being repeated: after a crash, or when the app and the background worker
  /// upgrade at the same time.
  Future<void> _toVersion2(Migrator m) => transaction(() async {
    // Takes the write lock before the first read.
    await customStatement('UPDATE device_state SET value = value WHERE 0');
    final columns = await customSelect("SELECT name FROM pragma_table_info('watches')").get();
    if (!columns.any((c) => c.read<String>('name') == watches.flight.name)) {
      await m.addColumn(watches, watches.flight);
    }
    // Synced rows used to keep local time; dates are ordered as text, so all
    // of them must be in UTC.
    const dates = {
      'watches': ['last_checked_at', 'last_success_at', 'created_at', 'updated_at'],
      'alert_rules': ['updated_at'],
      'price_observations': ['observed_at', 'pinned_at', 'departure_at'],
      'notification_prefs': ['updated_at'],
    };
    for (final MapEntry(key: table, value: names) in dates.entries) {
      for (final name in names) {
        await customStatement(
          "UPDATE $table SET $name = strftime('%Y-%m-%dT%H:%M:%fZ', $name) "
          "WHERE $name IS NOT NULL AND $name NOT LIKE '%Z' AND strftime('%s', $name) IS NOT NULL",
        );
      }
    }
  });
}
