import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/enums.dart';
import 'ids.dart';

final class StoredProfile {
  const StoredProfile({
    required this.id,
    required this.kind,
    required this.displayName,
    required this.locale,
    required this.displayCurrency,
    required this.market,
  });

  final String id;
  final ProfileKind kind;
  final String? displayName;
  final String locale;
  final DisplayCurrency displayCurrency;
  final MarketCode market;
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
    await _db.into(_db.profiles).insert(ProfilesCompanion.insert(
          id: id,
          kind: ProfileKind.guest,
          displayName: Value(name),
          locale: locale,
          displayCurrency: displayCurrency.currency.code,
          market: market.code,
          createdAt: now,
          updatedAt: now,
        ));
    return (await find(id))!;
  }

  /// Returns the first guest profile, creating one with the given defaults.
  Future<StoredProfile> ensureGuest({
    required String locale,
    required DisplayCurrency displayCurrency,
    required MarketCode market,
  }) async {
    final existing = await (_db.select(_db.profiles)
          ..where((p) => p.kind.equalsValue(ProfileKind.guest))
          ..orderBy([(p) => OrderingTerm.asc(p.createdAt)])
          ..limit(1))
        .getSingleOrNull();
    if (existing != null) return _map(existing);
    return createGuest(locale: locale, displayCurrency: displayCurrency, market: market);
  }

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
  Future<bool> delete(String id) async =>
      await (_db.delete(_db.profiles)..where((p) => p.id.equals(id))).go() > 0;

  static StoredProfile _map(ProfileRow row) => StoredProfile(
        id: row.id,
        kind: row.kind,
        displayName: row.displayName,
        locale: row.locale,
        displayCurrency: DisplayCurrency.values.firstWhere((c) => c.currency.code == row.displayCurrency),
        market: MarketCode(row.market),
      );
}
