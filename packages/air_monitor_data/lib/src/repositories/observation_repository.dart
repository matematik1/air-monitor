import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/enums.dart';
import 'device_repositories.dart';
import 'ids.dart';
import 'sync_queue_repository.dart';

final class StoredObservation {
  const StoredObservation({
    required this.id,
    required this.watchId,
    required this.providerId,
    required this.dataKind,
    required this.comparabilityKey,
    required this.dates,
    required this.total,
    required this.passengerCount,
    required this.completeness,
    required this.nature,
    required this.ageUncertainty,
    required this.isGroupEstimate,
    required this.outboundStops,
    required this.inboundStops,
    required this.departureAt,
    required this.carriers,
    required this.sellerName,
    required this.sellerUrl,
    required this.observedAt,
    required this.pinnedAt,
  });

  final String id;
  final String watchId;
  final String providerId;
  final ProviderDataKind dataKind;
  final String comparabilityKey;
  final DateCombination dates;
  final Money total;
  final int passengerCount;
  final PriceCompleteness completeness;
  final PriceNature nature;
  final Duration? ageUncertainty;
  final bool isGroupEstimate;
  final int outboundStops;
  final int? inboundStops;
  final DateTime departureAt;
  final List<String> carriers;
  final String sellerName;
  final Uri sellerUrl;
  final DateTime observedAt;
  final DateTime? pinnedAt;

  bool get isPinned => pinnedAt != null;

  FreshnessStatus freshness({required DateTime now}) =>
      FreshnessPolicy.forNature(nature).classify(observedAt: observedAt, now: now);
}

enum PinOutcome { pinned, alreadyPinned, limitReached, notFound }

/// Price history (PLAN 2.9 storage side). All calls are profile-scoped.
final class ObservationRepository {
  ObservationRepository(this._db, {this.retention = const RetentionPolicy(), DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final RetentionPolicy retention;
  final DateTime Function() _clock;
  late final SyncQueueRepository _queue = SyncQueueRepository(_db, clock: _clock);

  /// Newest prices of one watch that a caller may ask for; one more tells
  /// whether there are others.
  static const int maxHistory = 5000;

  /// Runs [action] so that either everything it stores stays or nothing.
  Future<T> atomically<T>(Future<T> Function() action) => _db.transaction(action);

  /// Emits the watch's history again whenever it changes.
  Stream<List<StoredObservation>> watchHistory({required String profileId, required String watchId}) =>
      (_db.select(_db.priceObservations)
            ..where((o) => o.profileId.equals(profileId) & o.watchId.equals(watchId))
            ..orderBy([(o) => OrderingTerm.desc(o.observedAt)])
            ..limit(500))
          .watch()
          .map((rows) => _readable(rows));

  Future<StoredObservation?> find({required String profileId, required String observationId}) async {
    final row = await (_db.select(
      _db.priceObservations,
    )..where((o) => o.id.equals(observationId) & o.profileId.equals(profileId))).getSingleOrNull();
    return row == null ? null : mapRow(row);
  }

  /// Stores one offer for a watch of [profileId]. Returns `null` if the
  /// watch does not belong to the profile. Demo offers are refused here as a
  /// second line of defence: synthetic prices never enter real history.
  Future<String?> record({
    required String profileId,
    required String watchId,
    required ProviderQuery query,
    required FareOffer offer,
  }) async {
    if (offer.isDemo) {
      throw ArgumentError('Demo offers must not be stored as observations');
    }
    final owned = await (_db.select(
      _db.watches,
    )..where((w) => w.id.equals(watchId) & w.profileId.equals(profileId))).getSingleOrNull();
    if (owned == null) return null;

    final key = ComparabilityKey.of(query, offer);
    final itinerary = offer.itinerary;
    final inbound = itinerary.inbound;

    // A cached source returns the same finding on every check until someone
    // searches again; keep one row per finding. When its age is unknown, its
    // time is only the time of asking and says nothing.
    final uncertainty = offer.ageUncertainty;
    final isUndated = uncertainty != null && uncertainty >= const Duration(days: 1);
    final total = offer.price.total.minorUnits;
    final known =
        await (_db.select(_db.priceObservations)
              ..where(
                (o) =>
                    o.watchId.equals(watchId) &
                    o.comparabilityKey.equals(key) &
                    (isUndated
                        ? o.providerId.equals(offer.providerId) &
                              o.observedAt.isSmallerOrEqualValue(offer.observedAt.add(clockTolerance))
                        : o.observedAt.equals(offer.observedAt) & o.totalMinor.equals(total)),
              )
              ..orderBy([(o) => OrderingTerm.desc(o.observedAt)])
              ..limit(1))
            .getSingleOrNull();
    // Of undated findings only the newest counts: a price that went back to
    // an earlier value is news.
    final isKnown =
        known != null &&
        (!isUndated ||
            known.totalMinor == total &&
                known.ageUncertaintyMinutes == uncertainty.inMinutes &&
                isWithin(known.observedAt, offer.observedAt, uncertainty));
    if (isKnown) return known.id;

    final carriers = <String>{
      for (final s in itinerary.outbound.segments) s.carrier,
      if (inbound != null)
        for (final s in inbound.segments) s.carrier,
    };
    final id = newId();
    await _db
        .into(_db.priceObservations)
        .insert(
          PriceObservationsCompanion.insert(
            id: id,
            watchId: watchId,
            profileId: profileId,
            providerId: offer.providerId,
            dataKind: offer.dataKind,
            comparabilityKey: key,
            outboundDate: query.dates.outbound.toIso(),
            inboundDate: Value(query.dates.inbound?.toIso()),
            totalMinor: offer.price.total.minorUnits,
            currency: offer.price.total.currency.code,
            passengerCount: offer.price.passengerCount,
            completeness: offer.price.completeness,
            nature: offer.nature,
            ageUncertaintyMinutes: Value(offer.ageUncertainty?.inMinutes),
            isGroupEstimate: Value(offer.price.isGroupEstimate),
            outboundStops: itinerary.outbound.stops,
            inboundStops: Value(inbound?.stops),
            departureAt: itinerary.outbound.departure.utc,
            carriers: carriers.take(8).join(','),
            sellerName: offer.seller.sellerName,
            sellerUrl: offer.seller.uri.toString(),
            observedAt: offer.observedAt,
          ),
        );
    await _queue.changed(SyncEntity.observation, id, profileId);
    return id;
  }

  /// Latest comparable total strictly before [before], for drop alerts.
  Future<Money?> lastComparableTotal({
    required String profileId,
    required String watchId,
    required String comparabilityKey,
    required DateTime before,
  }) async {
    final row =
        await (_db.select(_db.priceObservations)
              ..where(
                (o) =>
                    o.profileId.equals(profileId) &
                    o.watchId.equals(watchId) &
                    o.comparabilityKey.equals(comparabilityKey) &
                    o.observedAt.isSmallerThanValue(before.toUtc()),
              )
              ..orderBy([(o) => OrderingTerm.desc(o.observedAt)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : Money.ofMinor(row.totalMinor, Currency.parse(row.currency));
  }

  Future<List<StoredObservation>> history({required String profileId, required String watchId, int limit = 200}) async {
    final rows =
        await (_db.select(_db.priceObservations)
              ..where((o) => o.profileId.equals(profileId) & o.watchId.equals(watchId))
              ..orderBy([(o) => OrderingTerm.desc(o.observedAt)])
              ..limit(limit.clamp(1, maxHistory + 1)))
            .get();
    return _readable(rows);
  }

  Future<PinOutcome> pin({required String profileId, required String observationId}) {
    return _db.transaction(() async {
      final target = await (_db.select(
        _db.priceObservations,
      )..where((o) => o.id.equals(observationId) & o.profileId.equals(profileId))).getSingleOrNull();
      if (target == null) return PinOutcome.notFound;
      final pinned = await (_db.select(
        _db.priceObservations,
      )..where((o) => o.profileId.equals(profileId) & o.pinnedAt.isNotNull())).get();
      final refusal = retention.checkPin(_retained(target), pinned.map(_retained));
      switch (refusal) {
        case PinRefusal.alreadyPinned:
          return PinOutcome.alreadyPinned;
        case PinRefusal.limitReached:
          return PinOutcome.limitReached;
        case null:
          await (_db.update(_db.priceObservations)..where((o) => o.id.equals(observationId))).write(
            PriceObservationsCompanion(pinnedAt: Value(_clock().toUtc())),
          );
          await _queue.changed(SyncEntity.observation, observationId, profileId);
          return PinOutcome.pinned;
      }
    });
  }

  Future<bool> unpin({required String profileId, required String observationId}) async {
    final updated =
        await (_db.update(_db.priceObservations)
              ..where((o) => o.id.equals(observationId) & o.profileId.equals(profileId)))
            .write(const PriceObservationsCompanion(pinnedAt: Value(null)));
    if (updated == 1) await _queue.changed(SyncEntity.observation, observationId, profileId);
    return updated == 1;
  }

  /// Deletes expired, unpinned history and releases over-limit pins for all
  /// profiles on this device. Only rows that can be affected are loaded.
  Future<RetentionPlan> applyRetention() async {
    final now = _clock().toUtc();
    final trusted = await _trustedTime(now);
    if (trusted == null) return retention.plan(const [], now: now);
    final cutoff = trusted.subtract(retention.retention);
    return _db.transaction(() async {
      final candidates = await (_db.select(
        _db.priceObservations,
      )..where((o) => o.observedAt.isSmallerThanValue(cutoff) | o.pinnedAt.isNotNull())).get();
      final plan = retention.plan(candidates.map(_retained), now: trusted);
      if (plan.deleteIds.isNotEmpty) {
        // The cloud keeps a pinned price until it hears of the release, also
        // when nothing is left here to send.
        final unsent = {
          for (final q in await (_db.select(
            _db.syncQueue,
          )..where((q) => q.entity.equalsValue(SyncEntity.observation) & q.entityId.isIn(plan.deleteIds))).get())
            q.entityId,
        };
        for (final o in candidates.where((o) => plan.deleteIds.contains(o.id))) {
          if (o.pinnedAt != null || unsent.contains(o.id)) {
            await _queue.deleted(SyncEntity.observation, o.id, o.profileId);
          }
        }
        await (_db.delete(_db.priceObservations)..where((o) => o.id.isIn(plan.deleteIds))).go();
      }
      if (plan.unpinIds.isNotEmpty) {
        await (_db.update(
          _db.priceObservations,
        )..where((o) => o.id.isIn(plan.unpinIds))).write(const PriceObservationsCompanion(pinnedAt: Value(null)));
        // The cloud keeps pins for ever, so it has to learn about these too.
        for (final o in candidates.where((o) => plan.unpinIds.contains(o.id) && !plan.deleteIds.contains(o.id))) {
          await _queue.changed(SyncEntity.observation, o.id, o.profileId);
        }
      }
      return plan;
    });
  }

  /// The time up to which history may expire, or null. Deleting cannot be
  /// undone, so a clock that jumped ahead by more than [_maxJump] since the
  /// last pass has to keep saying the same for [_confirmAfter] first.
  Future<DateTime?> _trustedTime(DateTime now) async {
    final device = DeviceStateRepository(_db);
    Future<DateTime> trust(DateTime time, {DateTime? jump}) async {
      await device.writeTime(DeviceStateRepository.lastRetention, time);
      await device.write(DeviceStateRepository.clockJump, null);
      if (jump != null) await device.writeTime(DeviceStateRepository.clockJump, jump);
      return time;
    }

    final last = await device.readTime(DeviceStateRepository.lastRetention);
    if (last == null || (now.difference(last) <= _maxJump && !now.isBefore(last))) return trust(now);
    if (now.isBefore(last)) {
      // Set back: nothing expires early, only the reference has to follow.
      await device.writeTime(DeviceStateRepository.lastRetention, now);
      return null;
    }
    final since = await device.readTime(DeviceStateRepository.clockJump);
    if (since == null || now.isBefore(since)) {
      await device.writeTime(DeviceStateRepository.clockJump, now);
      return null;
    }
    if (now.difference(since) < _confirmAfter) return null;
    // Rarely opened, or another jump: this confirms the earlier reading only.
    if (now.difference(since) > _maxJump) return trust(since, jump: now);
    return trust(now);
  }

  static const Duration _maxJump = Duration(days: 2);
  static const Duration _confirmAfter = Duration(hours: 12);

  /// One unreadable row must not hide the others.
  static List<StoredObservation> _readable(List<ObservationRow> rows) {
    final result = <StoredObservation>[];
    for (final row in rows) {
      try {
        result.add(mapRow(row));
      } on Object {
        continue;
      }
    }
    return result;
  }

  static RetainedObservation _retained(ObservationRow row) =>
      RetainedObservation(id: row.id, profileId: row.profileId, observedAt: row.observedAt, pinnedAt: row.pinnedAt);

  /// Throws when the row holds values this version cannot represent.
  static StoredObservation mapRow(ObservationRow row) {
    final inbound = row.inboundDate;
    return StoredObservation(
      id: row.id,
      watchId: row.watchId,
      providerId: row.providerId,
      dataKind: row.dataKind,
      comparabilityKey: row.comparabilityKey,
      dates: DateCombination(TravelDate.parse(row.outboundDate), inbound == null ? null : TravelDate.parse(inbound)),
      total: Money.ofMinor(row.totalMinor, Currency.parse(row.currency)),
      passengerCount: row.passengerCount,
      completeness: row.completeness,
      nature: row.nature,
      ageUncertainty: row.ageUncertaintyMinutes == null ? null : Duration(minutes: row.ageUncertaintyMinutes!),
      isGroupEstimate: row.isGroupEstimate,
      outboundStops: row.outboundStops,
      inboundStops: row.inboundStops,
      departureAt: row.departureAt.toUtc(),
      carriers: row.carriers.isEmpty ? const [] : row.carriers.split(','),
      sellerName: row.sellerName,
      sellerUrl: Uri.parse(row.sellerUrl),
      observedAt: row.observedAt.toUtc(),
      pinnedAt: row.pinnedAt?.toUtc(),
    );
  }
}
