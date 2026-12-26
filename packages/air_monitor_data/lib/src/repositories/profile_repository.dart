import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/enums.dart';
import 'ids.dart';
import 'sync_queue_repository.dart';

final class StoredProfile {
  const StoredProfile({
    required this.id,
    required this.kind,
    required this.displayName,
    required this.locale,
    required this.displayCurrency,
    required this.market,
    required this.authUserId,
  });

  final String id;
  final ProfileKind kind;
  final String? displayName;
  final String locale;
  final DisplayCurrency displayCurrency;
  final MarketCode market;

  /// Supabase user id for account profiles.
  final String? authUserId;
}

/// Local profiles (PLAN 2.3). Guest profiles stay on this device.
final class ProfileRepository {
  ProfileRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  static const Set<String> supportedLocales = {'uk', 'en'};

  Future<StoredProfile> createGuest({
    String? displayName,
    required String locale,
    required DisplayCurrency displayCurrency,
    required MarketCode market,
  }) async {
    final name = displayName?.trim();
    if (name != null && (name.isEmpty || name.length > 40)) {
      throw ArgumentError.value(displayName, 'displayName', '1..40 characters');
    }
    if (!supportedLocales.contains(locale)) {
      throw ArgumentError.value(locale, 'locale', 'Unsupported locale');
    }
    final now = _clock().toUtc();
    final id = newId();
    await _db
        .into(_db.profiles)
        .insert(
          ProfilesCompanion.insert(
            id: id,
            kind: ProfileKind.guest,
            displayName: Value(name),
            locale: locale,
            displayCurrency: displayCurrency.currency.code,
            market: market.code,
            createdAt: now,
            updatedAt: now,
          ),
        );
    return (await find(id))!;
  }

  /// Returns the first guest profile, creating one with the given defaults.
  Future<StoredProfile> ensureGuest({
    required String locale,
    required DisplayCurrency displayCurrency,
    required MarketCode market,
  }) async {
    final existing =
        await (_db.select(_db.profiles)
              ..where((p) => p.kind.equalsValue(ProfileKind.guest))
              ..orderBy([(p) => OrderingTerm.asc(p.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    if (existing != null) return _map(existing);
    return createGuest(locale: locale, displayCurrency: displayCurrency, market: market);
  }

  /// Returns the profile linked to a signed-in user, creating it on first
  /// use with the settings of [template].
  Future<StoredProfile> ensureAccount({required String authUserId, required StoredProfile template}) =>
      _db.transaction(() async {
        final existing = await (_db.select(
          _db.profiles,
        )..where((p) => p.authUserId.equals(authUserId))).getSingleOrNull();
        if (existing != null) return _map(existing);
        final now = _clock().toUtc();
        final id = newId();
        await _db
            .into(_db.profiles)
            .insert(
              ProfilesCompanion.insert(
                id: id,
                kind: ProfileKind.account,
                authUserId: Value(authUserId),
                locale: template.locale,
                displayCurrency: template.displayCurrency.currency.code,
                market: template.market.code,
                createdAt: now,
                updatedAt: now,
              ),
            );
        return (await find(id))!;
      });

  /// Moves watches with their history and alerts to another profile, e.g.
  /// from guest to account after sign-in. Returns the number of watches.
  Future<int> moveWatches({required String from, required String to}) => _db.transaction(() async {
    final moved = await (_db.select(_db.watches)..where((w) => w.profileId.equals(from))).get();
    if (moved.isEmpty) return 0;
    final target = Value(to);
    await (_db.update(_db.watches)..where((w) => w.profileId.equals(from))).write(WatchesCompanion(profileId: target));
    final observations = await (_db.select(_db.priceObservations)..where((o) => o.profileId.equals(from))).get();
    await (_db.update(
      _db.priceObservations,
    )..where((o) => o.profileId.equals(from))).write(PriceObservationsCompanion(profileId: target));
    await (_db.update(
      _db.notificationDeliveries,
    )..where((d) => d.profileId.equals(from))).write(NotificationDeliveriesCompanion(profileId: target));
    final queue = SyncQueueRepository(_db, clock: _clock);
    for (final w in moved) {
      await queue.changed(SyncEntity.watch, w.id, to);
    }
    for (final o in observations) {
      await queue.changed(SyncEntity.observation, o.id, to);
    }
    return moved.length;
  });

  Future<void> updateSettings(String id, {String? locale, DisplayCurrency? displayCurrency, MarketCode? market}) async {
    if (locale != null && !supportedLocales.contains(locale)) {
      throw ArgumentError.value(locale, 'locale', 'Unsupported locale');
    }
    await (_db.update(_db.profiles)..where((p) => p.id.equals(id))).write(
      ProfilesCompanion(
        locale: locale == null ? const Value.absent() : Value(locale),
        displayCurrency: displayCurrency == null ? const Value.absent() : Value(displayCurrency.currency.code),
        market: market == null ? const Value.absent() : Value(market.code),
        updatedAt: Value(_clock().toUtc()),
      ),
    );
  }

  Stream<StoredProfile?> watch(String id) => (_db.select(
    _db.profiles,
  )..where((p) => p.id.equals(id))).watchSingleOrNull().map((row) => row == null ? null : _map(row));

  Future<StoredProfile?> find(String id) async {
    final row = await (_db.select(_db.profiles)..where((p) => p.id.equals(id))).getSingleOrNull();
    return row == null ? null : _map(row);
  }

  Future<List<StoredProfile>> list() async {
    final rows = await (_db.select(_db.profiles)..orderBy([(p) => OrderingTerm.asc(p.createdAt)])).get();
    return rows.map(_map).toList();
  }

  /// Deletes the profile and, via cascade, its watches, history and
  /// deliveries.
  Future<bool> delete(String id) async => await (_db.delete(_db.profiles)..where((p) => p.id.equals(id))).go() > 0;

  static StoredProfile _map(ProfileRow row) => StoredProfile(
    id: row.id,
    kind: row.kind,
    displayName: row.displayName,
    locale: row.locale,
    displayCurrency: DisplayCurrency.values.firstWhere((c) => c.currency.code == row.displayCurrency),
    market: MarketCode(row.market),
    authUserId: row.authUserId,
  );
}
