import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:drift/drift.dart';

import 'enums.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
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
])
class AppDatabase extends _$AppDatabase {
  /// Use `openEncryptedExecutor` for real data; tests may pass an
  /// in-memory executor.
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        // Future versions: add `from1To2` steps here; never edit v1 tables
        // in place (AGENTS.md: migrations are append-only, no data loss).
        onUpgrade: (m, from, to) async {
          throw UnsupportedError('No migration path from schema $from to $to');
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
