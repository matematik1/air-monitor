import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/enums.dart';
import 'ids.dart';
import 'sync_queue_repository.dart';

final class StoredWatch {
  const StoredWatch({
    required this.id,
    required this.profileId,
    required this.status,
    required this.criteria,
    required this.rule,
    required this.flight,
    required this.lastCheckedAt,
    required this.lastSuccessAt,
    required this.lastErrorCode,
  });

  final String id;
  final String profileId;
  final WatchStatus status;
  final SearchCriteria criteria;
  final AlertRule rule;

  /// The only flight to follow; `null` follows the cheapest one.
  final FlightChoice? flight;
  final DateTime? lastCheckedAt;

  /// Shown to the user as "last successful check" (never implied current).
  final DateTime? lastSuccessAt;
  final String? lastErrorCode;
}

sealed class CreateWatchResult {
  const CreateWatchResult();
}

final class WatchCreated extends CreateWatchResult {
  const WatchCreated(this.watch);
  final StoredWatch watch;
}

final class WatchCriteriaInvalid extends CreateWatchResult {
  const WatchCriteriaInvalid(this.issues);
  final List<CriteriaIssue> issues;
}

enum WatchCreateRefusal { profileNotFound, activeLimitReached, thresholdCurrencyMismatch }

final class WatchRefused extends CreateWatchResult {
  const WatchRefused(this.reason);
  final WatchCreateRefusal reason;
}

/// Watch CRUD (PLAN 2.8). Every read/write is scoped by [profileId]; a
/// watch id from another profile behaves as "not found".
final class WatchRepository {
  WatchRepository(
    this._db, {
    this.maxActiveWatches = 5,
    this.validator = const CriteriaValidator(),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final int maxActiveWatches;
  final CriteriaValidator validator;
  final DateTime Function() _clock;
  late final SyncQueueRepository _queue = SyncQueueRepository(_db, clock: _clock);

  Future<CreateWatchResult> create({
    required String profileId,
    required SearchCriteria criteria,
    required AlertRule rule,
    required TravelDate today,
    FlightChoice? flight,
  }) {
    final issues = validator.validate(criteria, today: today);
    if (issues.isNotEmpty) return Future.value(WatchCriteriaInvalid(issues));
    final max = rule.urgentMaxTotal;
    if (max != null && max.currency != criteria.displayCurrency.currency) {
      return Future.value(const WatchRefused(WatchCreateRefusal.thresholdCurrencyMismatch));
    }

    return _db.transaction(() async {
      final profile = await (_db.select(_db.profiles)..where((p) => p.id.equals(profileId))).getSingleOrNull();
      if (profile == null) return const WatchRefused(WatchCreateRefusal.profileNotFound);

      final active = await _countActive(profileId);
      if (active >= maxActiveWatches) {
        return const WatchRefused(WatchCreateRefusal.activeLimitReached);
      }

      final now = _clock().toUtc();
      final id = newId();
      await _db.into(_db.watches).insert(_toCompanion(id, profileId, criteria, flight, now));
      await _db.into(_db.alertRules).insert(_ruleCompanion(id, rule, now));
      await _queue.changed(SyncEntity.watch, id, profileId);
      return WatchCreated((await find(profileId: profileId, watchId: id))!);
    });
  }

  Future<StoredWatch?> find({required String profileId, required String watchId}) async {
    final query = _db.select(_db.watches).join([
      innerJoin(_db.alertRules, _db.alertRules.watchId.equalsExp(_db.watches.id)),
    ])..where(_db.watches.id.equals(watchId) & _db.watches.profileId.equals(profileId));
    final row = await query.getSingleOrNull();
    return row == null ? null : mapWatch(row.readTable(_db.watches), row.readTable(_db.alertRules));
  }

  Future<List<StoredWatch>> listForProfile(String profileId) async {
    final query =
        _db.select(_db.watches).join([innerJoin(_db.alertRules, _db.alertRules.watchId.equalsExp(_db.watches.id))])
          ..where(_db.watches.profileId.equals(profileId))
          ..orderBy([OrderingTerm.asc(_db.watches.createdAt)]);
    final rows = await query.get();
    return [for (final r in rows) mapWatch(r.readTable(_db.watches), r.readTable(_db.alertRules))];
  }

  /// Changes status; resuming respects the active-watch limit.
  /// Returns false if the watch is not this profile's or the limit is hit.
  Future<bool> setStatus({required String profileId, required String watchId, required WatchStatus status}) {
    return _db.transaction(() async {
      final current = await find(profileId: profileId, watchId: watchId);
      if (current == null) return false;
      if (status == WatchStatus.active &&
          current.status != WatchStatus.active &&
          await _countActive(profileId) >= maxActiveWatches) {
        return false;
      }
      final now = SyncQueueRepository.following(_clock(), await _lastEdit(watchId));
      final updated =
          await (_db.update(_db.watches)..where((w) => w.id.equals(watchId) & w.profileId.equals(profileId))).write(
            WatchesCompanion(status: Value(status), updatedAt: Value(now)),
          );
      if (updated == 1) await _queue.changed(SyncEntity.watch, watchId, profileId);
      return updated == 1;
    });
  }

  Future<DateTime?> _lastEdit(String watchId) async =>
      (await (_db.select(_db.watches)..where((w) => w.id.equals(watchId))).getSingleOrNull())?.updatedAt;

  /// Records the outcome of a check. A failure updates [lastCheckedAt] and
  /// the error code but never [lastSuccessAt]. `updatedAt` stays: it orders
  /// the user's own edits between devices, and a check is not one.
  Future<bool> recordCheck({
    required String profileId,
    required String watchId,
    required DateTime checkedAt,
    String? errorCode,
  }) async {
    final at = checkedAt.toUtc();
    final updated = await (_db.update(_db.watches)..where((w) => w.id.equals(watchId) & w.profileId.equals(profileId)))
        .write(
          WatchesCompanion(
            lastCheckedAt: Value(at),
            lastSuccessAt: errorCode == null ? Value(at) : const Value.absent(),
            lastErrorCode: Value(errorCode),
          ),
        );
    return updated == 1;
  }

  Future<bool> delete({required String profileId, required String watchId}) => _db.transaction(() async {
    final lastEdit = await _lastEdit(watchId);
    final deleted = await (_db.delete(
      _db.watches,
    )..where((w) => w.id.equals(watchId) & w.profileId.equals(profileId))).go();
    if (deleted == 1) await _queue.deleted(SyncEntity.watch, watchId, profileId, after: lastEdit);
    return deleted == 1;
  });

  /// Replaces the alert settings. A new max price re-arms urgent alerts
  /// because the stored threshold no longer matches.
  Future<bool> updateRule({required String profileId, required String watchId, required AlertRule rule}) =>
      _db.transaction(() async {
        final watch = await find(profileId: profileId, watchId: watchId);
        if (watch == null) return false;
        final max = rule.urgentMaxTotal;
        if (max != null && max.currency != watch.criteria.displayCurrency.currency) {
          throw ArgumentError('Max price must use the currency of the watch');
        }
        final now = SyncQueueRepository.following(_clock(), await _lastEdit(watchId));
        await (_db.update(
          _db.alertRules,
        )..where((r) => r.watchId.equals(watchId))).write(_ruleCompanion(watchId, rule, now));
        await (_db.update(
          _db.watches,
        )..where((w) => w.id.equals(watchId))).write(WatchesCompanion(updatedAt: Value(now)));
        await _queue.changed(SyncEntity.watch, watchId, profileId);
        return true;
      });

  /// Marks active watches whose last possible departure has passed as
  /// expired, and brings back those that expired only because the clock was
  /// wrong. Paused ones are left alone: nobody could tell later that they
  /// were paused. A trip of today or tomorrow is not brought back, or two
  /// devices in different time zones would undo each other's change.
  /// Nobody edited anything here and every device sees it by itself, so it
  /// neither counts as an edit nor travels.
  Future<int> expireOutdated({required TravelDate today}) async {
    var count = 0;
    for (final w in await _db.select(_db.watches).get()) {
      final TravelDate last;
      try {
        last = TravelDate.parse(w.outboundDate).addDays(w.outboundFlexDays);
      } on Object {
        continue; // one unreadable watch must not stop the others
      }
      final status = switch (w.status) {
        WatchStatus.active when last.isBefore(today) => WatchStatus.expired,
        WatchStatus.expired when today.addDays(1).isBefore(last) => WatchStatus.active,
        _ => w.status,
      };
      if (status == w.status) continue;
      count += await (_db.update(
        _db.watches,
      )..where((o) => o.id.equals(w.id))).write(WatchesCompanion(status: Value(status)));
    }
    return count;
  }

  /// Active watches for the monitor; only those of [profileIds] when given.
  /// Synced and moved watches may exceed [maxActiveWatches], but not by much.
  Future<List<StoredWatch>> listActive({Set<String>? profileIds}) async {
    final query =
        _db.select(_db.watches).join([innerJoin(_db.alertRules, _db.alertRules.watchId.equalsExp(_db.watches.id))])
          ..where(_db.watches.status.equalsValue(WatchStatus.active))
          ..orderBy([OrderingTerm.asc(_db.watches.createdAt)]);
    if (profileIds != null) query.where(_db.watches.profileId.isIn(profileIds));
    final perProfile = <String, int>{};
    final result = <StoredWatch>[];
    for (final r in await query.get()) {
      final row = r.readTable(_db.watches);
      final StoredWatch watch;
      try {
        watch = mapWatch(row, r.readTable(_db.alertRules));
      } on Object {
        continue; // one unreadable watch must not stop the others
      }
      final count = perProfile[row.profileId] = (perProfile[row.profileId] ?? 0) + 1;
      if (count <= maxActiveWatches * 4) result.add(watch);
    }
    return result;
  }

  Stream<List<StoredWatch>> watchForProfile(String profileId) {
    final query =
        _db.select(_db.watches).join([innerJoin(_db.alertRules, _db.alertRules.watchId.equalsExp(_db.watches.id))])
          ..where(_db.watches.profileId.equals(profileId))
          ..orderBy([OrderingTerm.asc(_db.watches.createdAt)]);
    return query.watch().map(
      (rows) => [for (final r in rows) mapWatch(r.readTable(_db.watches), r.readTable(_db.alertRules))],
    );
  }

  Future<int> _countActive(String profileId) async {
    final count = _db.watches.id.count();
    final query = _db.selectOnly(_db.watches)
      ..addColumns([count])
      ..where(_db.watches.profileId.equals(profileId) & _db.watches.status.equalsValue(WatchStatus.active));
    return (await query.getSingle()).read(count) ?? 0;
  }

  static WatchesCompanion _toCompanion(
    String id,
    String profileId,
    SearchCriteria c,
    FlightChoice? flight,
    DateTime now,
  ) {
    final inbound = c.inbound;
    return WatchesCompanion.insert(
      id: id,
      profileId: profileId,
      status: WatchStatus.active,
      originKind: c.origin.kind,
      originCode: c.origin.code,
      destinationKind: c.destination.kind,
      destinationCode: c.destination.code,
      tripType: c.tripType,
      outboundDate: c.outbound.date.toIso(),
      outboundFlexDays: c.outbound.flexDays,
      inboundDate: Value(inbound?.date.toIso()),
      inboundFlexDays: Value(inbound?.flexDays),
      adults: c.passengers.adults,
      childAges: Value(c.passengers.childAges.join(',')),
      cabin: c.cabin,
      market: c.market.code,
      displayCurrency: c.displayCurrency.currency.code,
      comparabilitySignature: c.comparabilitySignature,
      flight: Value(flight?.code),
      createdAt: now,
      updatedAt: now,
    );
  }

  static AlertRulesCompanion _ruleCompanion(String watchId, AlertRule rule, DateTime now) => AlertRulesCompanion.insert(
    watchId: watchId,
    dropThresholdBp: Value(rule.dropThresholdBasisPoints),
    urgentMaxMinor: Value(rule.urgentMaxTotal?.minorUnits),
    urgentMaxCurrency: Value(rule.urgentMaxTotal?.currency.code),
    alternativeDateDays: Value(rule.alternativeDateDays),
    dropCooldownMinutes: Value(rule.dropCooldown.inMinutes),
    maxAlertsPer24h: Value(rule.maxAlertsPer24h),
    updatedAt: now,
  );

  /// A record synced from another version may hold something unreadable; the
  /// watch then follows the cheapest flight.
  static FlightChoice? _flight(String? code) {
    try {
      return code == null ? null : FlightChoice.parse(code);
    } on FormatException {
      return null;
    }
  }

  static PlaceCode _place(PlaceKind kind, String code) =>
      kind == PlaceKind.airport ? PlaceCode.airport(code) : PlaceCode.city(code);

  /// Throws when the rows hold values this version cannot represent; synced
  /// rows are checked with it before they are stored.
  static StoredWatch mapWatch(WatchRow w, AlertRuleRow r) {
    final inboundDate = w.inboundDate;
    final criteria = SearchCriteria(
      origin: _place(w.originKind, w.originCode),
      destination: _place(w.destinationKind, w.destinationCode),
      tripType: w.tripType,
      outbound: DateWindow(TravelDate.parse(w.outboundDate), flexDays: w.outboundFlexDays),
      inbound: inboundDate == null ? null : DateWindow(TravelDate.parse(inboundDate), flexDays: w.inboundFlexDays ?? 0),
      passengers: Passengers(
        adults: w.adults,
        childAges: w.childAges.isEmpty ? const [] : w.childAges.split(',').map(int.parse).toList(),
      ),
      cabin: w.cabin,
      market: MarketCode(w.market),
      displayCurrency: DisplayCurrency.values.firstWhere((c) => c.currency.code == w.displayCurrency),
    );
    final maxMinor = r.urgentMaxMinor;
    final maxCurrency = r.urgentMaxCurrency;
    final rule = AlertRule(
      dropThresholdBasisPoints: r.dropThresholdBp,
      urgentMaxTotal: maxMinor == null || maxCurrency == null
          ? null
          : Money.ofMinor(maxMinor, Currency.parse(maxCurrency)),
      alternativeDateDays: r.alternativeDateDays,
      dropCooldown: Duration(minutes: r.dropCooldownMinutes),
      maxAlertsPer24h: r.maxAlertsPer24h,
    );
    return StoredWatch(
      id: w.id,
      profileId: w.profileId,
      status: w.status,
      criteria: criteria,
      rule: rule,
      flight: _flight(w.flight),
      lastCheckedAt: w.lastCheckedAt?.toUtc(),
      lastSuccessAt: w.lastSuccessAt?.toUtc(),
      lastErrorCode: w.lastErrorCode,
    );
  }
}
