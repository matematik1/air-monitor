import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/enums.dart';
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

  /// Emits the watch's history again whenever it changes.
  Stream<List<StoredObservation>> watchHistory({required String profileId, required String watchId}) =>
      (_db.select(_db.priceObservations)
            ..where((o) => o.profileId.equals(profileId) & o.watchId.equals(watchId))
            ..orderBy([(o) => OrderingTerm.desc(o.observedAt)])
            ..limit(500))
          .watch()
          .map((rows) => rows.map(_map).toList());

  Future<StoredObservation?> find({required String profileId, required String observationId}) async {
    final row = await (_db.select(
      _db.priceObservations,
    )..where((o) => o.id.equals(observationId) & o.profileId.equals(profileId))).getSingleOrNull();
    return row == null ? null : _map(row);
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
    // searches again; keep one row per finding.
    final duplicate =
        await (_db.select(_db.priceObservations)
              ..where(
                (o) =>
                    o.watchId.equals(watchId) &
                    o.comparabilityKey.equals(key) &
                    o.observedAt.equals(offer.observedAt) &
                    o.totalMinor.equals(offer.price.total.minorUnits),
              )
              ..limit(1))
            .getSingleOrNull();
    if (duplicate != null) return duplicate.id;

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
              ..limit(limit.clamp(1, 500)))
            .get();
    return rows.map(_map).toList();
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
  Future<RetentionPlan> applyRetention() {
    final now = _clock().toUtc();
    final cutoff = now.subtract(retention.retention);
    return _db.transaction(() async {
      final candidates = await (_db.select(
        _db.priceObservations,
      )..where((o) => o.observedAt.isSmallerThanValue(cutoff) | o.pinnedAt.isNotNull())).get();
      final plan = retention.plan(candidates.map(_retained), now: now);
      if (plan.deleteIds.isNotEmpty) {
        await (_db.delete(_db.priceObservations)..where((o) => o.id.isIn(plan.deleteIds))).go();
      }
      if (plan.unpinIds.isNotEmpty) {
        await (_db.update(
          _db.priceObservations,
        )..where((o) => o.id.isIn(plan.unpinIds))).write(const PriceObservationsCompanion(pinnedAt: Value(null)));
      }
      return plan;
    });
  }

  static RetainedObservation _retained(ObservationRow row) =>
      RetainedObservation(id: row.id, profileId: row.profileId, observedAt: row.observedAt, pinnedAt: row.pinnedAt);

  static StoredObservation _map(ObservationRow row) {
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
