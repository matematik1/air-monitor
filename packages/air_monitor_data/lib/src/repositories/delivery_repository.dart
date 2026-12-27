import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/enums.dart';
import 'ids.dart';

final class StoredDelivery {
  const StoredDelivery({
    required this.id,
    required this.profileId,
    required this.watchId,
    required this.observationId,
    required this.kind,
    required this.channel,
    required this.status,
    required this.extraDates,
    required this.previousMinor,
    required this.attempts,
    required this.nextAttemptAt,
    required this.lastErrorCode,
    required this.createdAt,
    required this.sentAt,
    required this.idempotencyKey,
  });

  final String id;
  final String profileId;
  final String watchId;
  final String? observationId;
  final AlertKind kind;
  final NotificationChannel channel;
  final DeliveryStatus status;
  final int extraDates;
  final int? previousMinor;
  final int attempts;
  final DateTime? nextAttemptAt;
  final String? lastErrorCode;
  final DateTime createdAt;
  final DateTime? sentAt;

  /// Names the alert itself, whichever channel carries it.
  final String idempotencyKey;
}

/// Alert outbox (PLAN 4.6): idempotent per alert and channel, bounded
/// retries with backoff, and the history the alert rules need.
final class DeliveryRepository {
  DeliveryRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const int maxAttempts = 5;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// Queues [decision] for every channel; repeated calls change nothing.
  Future<int> enqueue({
    required String profileId,
    required AlertDecision decision,
    required String observationId,
    required Set<NotificationChannel> channels,
    int extraDates = 0,
    DateTime? notBefore,
  }) => _db.transaction(() async {
    var added = 0;
    for (final channel in channels) {
      final inserted = await _db
          .into(_db.notificationDeliveries)
          .insertReturningOrNull(
            NotificationDeliveriesCompanion.insert(
              id: newId(),
              profileId: profileId,
              watchId: decision.watchId,
              observationId: Value(observationId),
              kind: decision.kind,
              channel: channel,
              idempotencyKey: decision.idempotencyKey,
              status: DeliveryStatus.pending,
              extraDates: Value(extraDates),
              previousMinor: Value(decision.previousTotal?.minorUnits),
              nextAttemptAt: Value(notBefore?.toUtc()),
              createdAt: _clock().toUtc(),
            ),
            mode: InsertMode.insertOrIgnore,
          );
      if (inserted != null) added++;
    }
    return added;
  });

  /// Alerts of this watch that were queued before, whatever became of them.
  Future<Set<String>> knownKeys(String watchId) async {
    final key = _db.notificationDeliveries.idempotencyKey;
    final query = _db.selectOnly(_db.notificationDeliveries, distinct: true)
      ..addColumns([key])
      ..where(_db.notificationDeliveries.watchId.equals(watchId));
    return {for (final row in await query.get()) row.read(key)!};
  }

  /// An alert about a price is worthless after this time.
  static const Duration usefulFor = Duration(hours: 24);

  /// Alerts to send now through [channels]; those of other channels wait
  /// until a process that has them runs. Outdated ones are given up.
  /// [profileIds] limits them to people who may see them on this device now.
  Future<List<StoredDelivery>> due({
    required Set<NotificationChannel> channels,
    Set<String>? profileIds,
    int limit = 20,
  }) async {
    final now = _clock().toUtc();
    final waiting = [DeliveryStatus.pending, DeliveryStatus.failed];
    await (_db.update(_db.notificationDeliveries)..where(
          (d) => d.status.isInValues(waiting) & d.createdAt.isSmallerThanValue(now.subtract(usefulFor)),
        ))
        .write(
          const NotificationDeliveriesCompanion(
            status: Value(DeliveryStatus.abandoned),
            lastErrorCode: Value('outdated'),
            nextAttemptAt: Value(null),
          ),
        );
    final rows =
        await (_db.select(_db.notificationDeliveries)
              ..where(
                (d) =>
                    d.status.isInValues(waiting) &
                    d.channel.isInValues(channels) &
                    (profileIds == null ? const Constant(true) : d.profileId.isIn(profileIds)) &
                    (d.nextAttemptAt.isNull() | d.nextAttemptAt.isSmallerOrEqualValue(now)),
              )
              ..orderBy([(d) => OrderingTerm.asc(d.createdAt)])
              ..limit(limit))
            .get();
    return rows.map(_map).toList();
  }

  Future<void> markSent(String id) => (_db.update(_db.notificationDeliveries)..where((d) => d.id.equals(id))).write(
    NotificationDeliveriesCompanion(
      status: const Value(DeliveryStatus.sent),
      sentAt: Value(_clock().toUtc()),
      nextAttemptAt: const Value(null),
      lastErrorCode: const Value(null),
    ),
  );

  /// Schedules another attempt after 1, 5, 25, 125 minutes, then gives up.
  Future<void> markFailed(StoredDelivery delivery, String errorCode, {bool permanent = false}) async {
    final attempts = delivery.attempts + 1;
    final abandon = permanent || attempts >= maxAttempts;
    var minutes = 1;
    for (var i = 1; i < attempts; i++) {
      minutes *= 5;
    }
    await (_db.update(_db.notificationDeliveries)..where((d) => d.id.equals(delivery.id))).write(
      NotificationDeliveriesCompanion(
        status: Value(abandon ? DeliveryStatus.abandoned : DeliveryStatus.failed),
        attempts: Value(attempts),
        lastErrorCode: Value(errorCode),
        nextAttemptAt: Value(abandon ? null : _clock().toUtc().add(Duration(minutes: minutes))),
      ),
    );
  }

  /// Alerts of this watch, counted once per alert however many channels.
  Future<AlertHistory> history(String watchId) async {
    final now = _clock();
    final rows =
        await (_db.select(_db.notificationDeliveries)
              ..where((d) => d.watchId.equals(watchId))
              ..orderBy([(d) => OrderingTerm.desc(d.createdAt)])
              ..limit(200))
            .get();
    DateTime? lastDrop;
    final recent = <String>{};
    for (final row in rows) {
      // One from the future would hide the honest ones behind it.
      final isPast = !row.createdAt.isAfter(now.add(clockTolerance));
      if (isPast && row.kind == AlertKind.priceDrop) lastDrop ??= row.createdAt.toUtc();
      if (isWithin(row.createdAt, now, const Duration(hours: 24))) recent.add(row.idempotencyKey);
    }
    return AlertHistory(lastDropAlertAt: lastDrop, alertsInLast24h: recent.length);
  }

  Stream<List<StoredDelivery>> watchForProfile(String profileId, {int limit = 100}) =>
      (_db.select(_db.notificationDeliveries)
            ..where((d) => d.profileId.equals(profileId))
            ..orderBy([(d) => OrderingTerm.desc(d.createdAt)])
            ..limit(limit))
          .watch()
          .map((rows) => rows.map(_map).toList());

  Future<ThresholdState?> thresholdState(String watchId, String comparabilityKey) async {
    final row = await (_db.select(
      _db.thresholdStates,
    )..where((t) => t.watchId.equals(watchId) & t.comparabilityKey.equals(comparabilityKey))).getSingleOrNull();
    return row == null
        ? null
        : ThresholdState(
            atOrBelow: row.atOrBelow,
            threshold: Money.ofMinor(row.thresholdMinor, Currency.parse(row.thresholdCurrency)),
          );
  }

  Future<void> saveThresholdState(String watchId, String comparabilityKey, ThresholdState state) => _db
      .into(_db.thresholdStates)
      .insertOnConflictUpdate(
        ThresholdStatesCompanion.insert(
          watchId: watchId,
          comparabilityKey: comparabilityKey,
          atOrBelow: state.atOrBelow,
          thresholdMinor: state.threshold.minorUnits,
          thresholdCurrency: state.threshold.currency.code,
          updatedAt: _clock().toUtc(),
        ),
      );

  static StoredDelivery _map(DeliveryRow r) => StoredDelivery(
    id: r.id,
    profileId: r.profileId,
    watchId: r.watchId,
    observationId: r.observationId,
    kind: r.kind,
    channel: r.channel,
    status: r.status,
    extraDates: r.extraDates,
    previousMinor: r.previousMinor,
    attempts: r.attempts,
    nextAttemptAt: r.nextAttemptAt?.toUtc(),
    lastErrorCode: r.lastErrorCode,
    createdAt: r.createdAt.toUtc(),
    sentAt: r.sentAt?.toUtc(),
    idempotencyKey: r.idempotencyKey,
  );
}
