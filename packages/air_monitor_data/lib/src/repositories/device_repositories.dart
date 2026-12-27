import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// Persistent daily call counter per provider.
final class DatabaseQuotaStore implements QuotaStore {
  DatabaseQuotaStore(this._db);

  final AppDatabase _db;

  @override
  Future<int> used(String providerId, String utcDay) async {
    final row = await (_db.select(
      _db.providerUsage,
    )..where((u) => u.providerId.equals(providerId) & u.utcDay.equals(utcDay))).getSingleOrNull();
    return row?.calls ?? 0;
  }

  @override
  Future<int> increment(String providerId, String utcDay) => _db.transaction(() async {
    await (_db.delete(_db.providerUsage)..where((u) => u.utcDay.isSmallerThanValue(utcDay))).go();
    final calls = await used(providerId, utcDay) + 1;
    await _db
        .into(_db.providerUsage)
        .insertOnConflictUpdate(ProviderUsageCompanion.insert(providerId: providerId, utcDay: utcDay, calls: calls));
    return calls;
  });
}

/// Exchange-rate snapshots; keeps the last 30.
final class ExchangeRateRepository {
  ExchangeRateRepository(this._db);

  final AppDatabase _db;

  Future<void> save(ExchangeRateSnapshot snapshot) => _db.transaction(() async {
    final day = snapshot.rateDate.toIso();
    await (_db.delete(
      _db.exchangeRateSnapshots,
    )..where((s) => s.source.equals(snapshot.source) & s.rateDate.equals(day))).go();
    final id = await _db
        .into(_db.exchangeRateSnapshots)
        .insert(
          ExchangeRateSnapshotsCompanion.insert(source: snapshot.source, rateDate: day, fetchedAt: snapshot.fetchedAt),
        );
    for (final entry in snapshot.uahPerUnit.entries) {
      if (entry.key == Currency.uah) continue;
      await _db
          .into(_db.exchangeRates)
          .insert(
            ExchangeRatesCompanion.insert(
              snapshotId: id,
              currency: entry.key.code,
              numerator: entry.value.numerator.toString(),
              denominator: entry.value.denominator.toString(),
            ),
          );
    }
    final keep =
        await (_db.select(_db.exchangeRateSnapshots)
              ..orderBy([(s) => OrderingTerm.desc(s.rateDate)])
              ..limit(30))
            .map((s) => s.id)
            .get();
    await (_db.delete(_db.exchangeRateSnapshots)..where((s) => s.id.isNotIn(keep))).go();
  });

  Future<ExchangeRateSnapshot?> latest() async {
    final row =
        await (_db.select(_db.exchangeRateSnapshots)
              ..orderBy([(s) => OrderingTerm.desc(s.rateDate)])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    final rates = await (_db.select(_db.exchangeRates)..where((r) => r.snapshotId.equals(row.id))).get();
    return ExchangeRateSnapshot(
      source: row.source,
      rateDate: TravelDate.parse(row.rateDate),
      fetchedAt: row.fetchedAt,
      uahPerUnit: {
        for (final r in rates)
          if (Currency.tryParse(r.currency) case final currency?)
            currency: Rational(BigInt.parse(r.numerator), BigInt.parse(r.denominator)),
      },
    );
  }
}

/// Device-local key/value facts (last run, chosen profile). Never secrets.
final class DeviceStateRepository {
  DeviceStateRepository(this._db);

  static const activeProfile = 'active_profile';
  static const lastMonitorRun = 'last_monitor_run';
  static const lastMonitorSuccess = 'last_monitor_success';
  static const lastRetention = 'last_retention';

  /// Since when the clock has been far ahead of the last pass.
  static const clockJump = 'clock_jump';
  static const cloudCursor = 'cloud_cursor';

  /// The latest time seen in the cloud while it was ahead of this clock.
  static const cloudTime = 'cloud_time';
  static const lastSyncSuccess = 'last_sync_success';
  static const checkHour = 'check_hour';
  static const minimizeToTray = 'minimize_to_tray';
  static const welcomeSeen = 'welcome_seen';
  static const livePrices = 'live_prices';
  static const livePausedUntil = 'live_paused_until';

  /// Name of the last lasting problem of live prices; absent when they work.
  static const liveProblem = 'live_problem';

  final AppDatabase _db;

  Future<String?> read(String key) async =>
      (await (_db.select(_db.deviceState)..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  Future<void> write(String key, String? value) async {
    if (value == null) {
      await (_db.delete(_db.deviceState)..where((s) => s.key.equals(key))).go();
    } else {
      await _db.into(_db.deviceState).insertOnConflictUpdate(DeviceStateCompanion.insert(key: key, value: value));
    }
  }

  Future<DateTime?> readTime(String key) async => DateTime.tryParse(await read(key) ?? '')?.toUtc();

  Future<void> writeTime(String key, DateTime value) => write(key, value.toUtc().toIso8601String());

  Stream<String?> watch(String key) =>
      (_db.select(_db.deviceState)..where((s) => s.key.equals(key))).watchSingleOrNull().map((r) => r?.value);
}
