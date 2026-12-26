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
      if (from < 2) await m.addColumn(watches, watches.flight);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
