import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:drift/drift.dart';
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../database/app_database.dart';
import 'device_repositories.dart';
import 'observation_repository.dart';
import 'watch_repository.dart';

/// Cloud form of one record. [data] holds only fields the other devices
/// need; ids of local profiles, secrets and channel contacts are left out.
final class SyncRecord {
  const SyncRecord({required this.id, required this.data, required this.updatedAt, this.parentId, this.pinnedAt});

  final String id;

  /// Watch id of an observation.
  final String? parentId;
  final Map<String, dynamic> data;
  final DateTime updatedAt;
  final DateTime? pinnedAt;
}

/// Reads and writes records for the cloud mirror. Writes from the cloud are
/// not queued again.
final class SyncRepository {
  SyncRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;
  static const _utc = _UtcSerializer();

  /// Each device checks prices itself, so these never travel.
  static const _ownToDevice = {'lastCheckedAt', 'lastSuccessAt', 'lastErrorCode'};

  Future<SyncRecord?> watch(String profileId, String id) async {
    final row = await (_db.select(
      _db.watches,
    )..where((w) => w.id.equals(id) & w.profileId.equals(profileId))).getSingleOrNull();
    final rule = await (_db.select(_db.alertRules)..where((r) => r.watchId.equals(id))).getSingleOrNull();
    if (row == null || rule == null) return null;
    return SyncRecord(
      id: id,
      updatedAt: await sendable(row.updatedAt),
      data: {
        'watch': row.toJson()
          ..remove('profileId')
          ..removeWhere((key, _) => _ownToDevice.contains(key)),
        'rule': rule.toJson(),
      },
    );
  }

  Future<SyncRecord?> observation(String profileId, String id) async {
    final row = await (_db.select(
      _db.priceObservations,
    )..where((o) => o.id.equals(id) & o.profileId.equals(profileId))).getSingleOrNull();
    if (row == null) return null;
    return SyncRecord(
      id: id,
      parentId: row.watchId,
      updatedAt: row.observedAt.toUtc(),
      pinnedAt: row.pinnedAt == null ? null : await sendable(row.pinnedAt!),
      data: row.toJson()
        ..remove('profileId')
        ..remove('pinnedAt'),
    );
  }

  Future<SyncRecord?> preferences(String profileId) async {
    final row = await (_db.select(
      _db.notificationPrefs,
    )..where((p) => p.profileId.equals(profileId))).getSingleOrNull();
    if (row == null) return null;
    return SyncRecord(
      id: profileId,
      updatedAt: await sendable(row.updatedAt),
      data: row.toJson()
        ..remove('profileId')
        ..remove('updatedAt'),
    );
  }

  /// Last writer wins, but a local time from the future comes from a wrong
  /// clock and must not hold off the others until then. The cloud refuses
  /// such times itself; one that looks so here means that this clock is slow,
  /// and skipping the record would lose it for good.
  Future<bool> _isNewer(DateTime cloud, DateTime? local) async {
    final device = DeviceStateRepository(_db);
    final known = await device.readTime(DeviceStateRepository.cloudTime);
    if (cloud.isAfter(_clock()) && (known == null || cloud.isAfter(known))) {
      await device.writeTime(DeviceStateRepository.cloudTime, cloud);
    }
    return local == null || (await sendable(local)).isBefore(local.toUtc()) || cloud.isAfter(local.toUtc());
  }

  /// [time], or now when it is a time the cloud would refuse. What the cloud
  /// has accepted before proves how late it is at least.
  Future<DateTime> sendable(DateTime time) async {
    var now = _clock().toUtc();
    final known = await DeviceStateRepository(_db).readTime(DeviceStateRepository.cloudTime);
    if (known != null && known.isAfter(now)) now = known.toUtc();
    return time.toUtc().isAfter(now.add(_clockSlack)) ? now : time.toUtc();
  }

  /// The server accepts as much.
  static const _clockSlack = Duration(minutes: 10);

  static const _validator = CriteriaValidator();
  static const _maxCooldown = Duration(days: 30);

  /// Applies a watch from the cloud if it is newer (last writer wins).
  /// Returns false when it was ignored or malformed.
  Future<bool> applyWatch(String profileId, SyncRecord record) => _guard(
    () => _db.transaction(() async {
      final local = await (_db.select(_db.watches)..where((w) => w.id.equals(record.id))).getSingleOrNull();
      if (local != null && local.profileId != profileId) return false;
      if (!await _isNewer(record.updatedAt, local?.updatedAt)) return false;
      final watch = WatchRow.fromJson({
        ...record.data['watch'] as Map<String, dynamic>,
        'id': record.id,
        'profileId': profileId,
        // Older versions still send them.
        for (final key in _ownToDevice) key: null,
      }, serializer: _utc).copyWith(
        updatedAt: record.updatedAt.toUtc(),
        lastCheckedAt: Value(local?.lastCheckedAt?.toUtc()),
        lastSuccessAt: Value(local?.lastSuccessAt?.toUtc()),
        lastErrorCode: Value(local?.lastErrorCode),
      );
      final rule = AlertRuleRow.fromJson(
        {...record.data['rule'] as Map<String, dynamic>, 'watchId': record.id},
        serializer: _utc,
      );
      // A record this version cannot show must not hide all the others.
      final checked = WatchRepository.mapWatch(watch, rule);
      // Huge windows would expand into millions of dates.
      if (!_validator.isBounded(checked.criteria) || checked.rule.dropCooldown > _maxCooldown) return false;
      await _db.into(_db.watches).insertOnConflictUpdate(watch);
      await _db.into(_db.alertRules).insertOnConflictUpdate(rule);
      return true;
    }),
  );

  Future<bool> deleteWatch(String profileId, String id) async =>
      await (_db.delete(_db.watches)..where((w) => w.id.equals(id) & w.profileId.equals(profileId))).go() == 1;

  /// Observations never change except for the pin.
  Future<bool> applyObservation(String profileId, SyncRecord record) => _guard(
    () => _db.transaction(() async {
      final watch = await (_db.select(
        _db.watches,
      )..where((w) => w.id.equals(record.parentId ?? '') & w.profileId.equals(profileId))).getSingleOrNull();
      if (watch == null) return false;
      final known = await (_db.select(
        _db.priceObservations,
      )..where((o) => o.id.equals(record.id))).getSingleOrNull();
      if (known != null && known.profileId != profileId) return false;
      final row = ObservationRow.fromJson({
        ...record.data,
        'id': record.id,
        'watchId': watch.id,
        'profileId': profileId,
        'pinnedAt': record.pinnedAt?.millisecondsSinceEpoch,
        'observedAt': record.updatedAt.millisecondsSinceEpoch,
      }, serializer: _utc);
      if (row.totalMinor <= 0) return false;
      ObservationRepository.mapRow(row); // throws when it cannot be shown
      await _db.into(_db.priceObservations).insertOnConflictUpdate(row);
      return true;
    }),
  );

  Future<bool> applyPreferences(String profileId, SyncRecord record) => _guard(() async {
    final local = await (_db.select(
      _db.notificationPrefs,
    )..where((p) => p.profileId.equals(profileId))).getSingleOrNull();
    if (!await _isNewer(record.updatedAt, local?.updatedAt)) return false;
    await _db
        .into(_db.notificationPrefs)
        .insertOnConflictUpdate(
          NotificationPrefsRow.fromJson({
            ...record.data,
            'profileId': profileId,
            'updatedAt': record.updatedAt.millisecondsSinceEpoch,
          }, serializer: _utc),
        );
    return true;
  });

  /// A record written by a newer or broken version must not stop the sync.
  static Future<bool> _guard(Future<bool> Function() action) async {
    try {
      return await action();
    } on TypeError {
      return false;
    } on ArgumentError {
      return false;
    } on FormatException {
      return false;
    } on StateError {
      return false;
    } on InvalidDataException {
      return false;
    } on SqliteException catch (e) {
      if (e.resultCode != _constraint) rethrow;
      return false;
    } on DriftRemoteException catch (e) {
      final cause = e.remoteCause;
      if (cause is! InvalidDataException && !(cause is SqliteException && cause.resultCode == _constraint)) rethrow;
      return false;
    }
  }

  /// SQLite's primary result code for a violated constraint. A lock or a disk
  /// error is not the record's fault and stops the sync instead.
  static const int _constraint = 19;
}

/// Reads instants as UTC. Dates are stored as text and ordered as text, so a
/// local time among them would break the order.
final class _UtcSerializer extends ValueSerializer {
  const _UtcSerializer();

  static const _base = ValueSerializer.defaults();

  @override
  T fromJson<T>(dynamic json) {
    final value = _base.fromJson<T>(json);
    return value is DateTime ? value.toUtc() as T : value;
  }

  @override
  dynamic toJson<T>(T value) => _base.toJson<T>(value);
}
