import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:drift/drift.dart';

import 'enums.dart';

// Schema v2 (PLAN 2.2; v2 adds `Watches.flight`). All instants are UTC; calendar dates are
// `YYYY-MM-DD` text; money is integer minor units plus ISO currency code.

/// Family member / guest profile on this device. Minimal PII: an optional
/// short nickname to tell profiles apart (deleted with the profile).
@DataClassName('ProfileRow')
class Profiles extends Table {
  TextColumn get id => text()();
  TextColumn get kind => textEnum<ProfileKind>()();
  TextColumn get displayName => text().withLength(min: 1, max: 40).nullable()();

  /// Supabase Auth user id for account profiles; null for guests.
  TextColumn get authUserId => text().nullable().unique()();
  TextColumn get locale => text().withLength(min: 2, max: 5)();
  TextColumn get displayCurrency => text().withLength(min: 3, max: 3)();
  TextColumn get market => text().withLength(min: 2, max: 2)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WatchRow')
@TableIndex(name: 'watches_profile_status', columns: {#profileId, #status})
class Watches extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get status => textEnum<WatchStatus>()();
  TextColumn get originKind => textEnum<PlaceKind>()();
  TextColumn get originCode => text().withLength(min: 3, max: 3)();
  TextColumn get destinationKind => textEnum<PlaceKind>()();
  TextColumn get destinationCode => text().withLength(min: 3, max: 3)();
  TextColumn get tripType => textEnum<TripType>()();
  TextColumn get outboundDate => text().withLength(min: 10, max: 10)();
  IntColumn get outboundFlexDays => integer()();
  TextColumn get inboundDate => text().withLength(min: 10, max: 10).nullable()();
  IntColumn get inboundFlexDays => integer().nullable()();
  IntColumn get adults => integer()();

  /// Comma-separated child ages on the travel date, e.g. `1,7`; no birth dates.
  TextColumn get childAges => text().withLength(max: 40).withDefault(const Constant(''))();
  TextColumn get cabin => textEnum<CabinClass>()();
  TextColumn get market => text().withLength(min: 2, max: 2)();
  TextColumn get displayCurrency => text().withLength(min: 3, max: 3)();

  /// `SearchCriteria.comparabilitySignature` at creation time.
  TextColumn get comparabilitySignature => text()();

  /// Designator of the only outbound flight to follow, e.g. `FR2204`; null
  /// follows the cheapest one. Added in schema v2.
  TextColumn get flight => text().withLength(min: 3, max: 8).nullable()();
  DateTimeColumn get lastCheckedAt => dateTime().nullable()();
  DateTimeColumn get lastSuccessAt => dateTime().nullable()();
  TextColumn get lastErrorCode => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One rule per watch (core `AlertRule`).
@DataClassName('AlertRuleRow')
class AlertRules extends Table {
  TextColumn get watchId => text().references(Watches, #id, onDelete: KeyAction.cascade)();
  IntColumn get dropThresholdBp => integer().withDefault(const Constant(400))();
  IntColumn get urgentMaxMinor => integer().nullable()();
  TextColumn get urgentMaxCurrency => text().withLength(min: 3, max: 3).nullable()();
  IntColumn get alternativeDateDays => integer().withDefault(const Constant(1))();
  IntColumn get dropCooldownMinutes => integer().withDefault(const Constant(720))();
  IntColumn get maxAlertsPer24h => integer().withDefault(const Constant(3))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {watchId};
}

/// Observed fares. `pinnedAt` replaces a separate PinnedObservation table:
/// at most 3 pinned rows per profile (core `RetentionPolicy`).
@DataClassName('ObservationRow')
@TableIndex(name: 'obs_watch_key_time', columns: {#watchId, #comparabilityKey, #observedAt})
@TableIndex(name: 'obs_profile_time', columns: {#profileId, #observedAt})
class PriceObservations extends Table {
  TextColumn get id => text()();
  TextColumn get watchId => text().references(Watches, #id, onDelete: KeyAction.cascade)();
  TextColumn get profileId => text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get providerId => text().withLength(min: 2, max: 32)();
  TextColumn get dataKind => textEnum<ProviderDataKind>()();
  TextColumn get comparabilityKey => text().withLength(min: 1, max: 4000)();
  TextColumn get outboundDate => text().withLength(min: 10, max: 10)();
  TextColumn get inboundDate => text().withLength(min: 10, max: 10).nullable()();
  IntColumn get totalMinor => integer()();
  TextColumn get currency => text().withLength(min: 3, max: 3)();
  IntColumn get passengerCount => integer()();
  TextColumn get completeness => textEnum<PriceCompleteness>()();

  /// Live quote, cached observation or typed in by the user.
  TextColumn get nature => textEnum<PriceNature>()();

  /// Set when the price may be older than [observedAt] by up to this much.
  IntColumn get ageUncertaintyMinutes => integer().nullable()();

  /// Total is one quoted price multiplied by the number of passengers.
  BoolColumn get isGroupEstimate => boolean().withDefault(const Constant(false))();
  IntColumn get outboundStops => integer()();
  IntColumn get inboundStops => integer().nullable()();
  DateTimeColumn get departureAt => dateTime()();

  /// Marketing carriers in order, e.g. `PS,LO`.
  TextColumn get carriers => text().withLength(max: 64)();
  TextColumn get sellerName => text().withLength(min: 1, max: 80)();
  TextColumn get sellerUrl => text().withLength(min: 9, max: 2048)();
  DateTimeColumn get observedAt => dateTime()();
  DateTimeColumn get pinnedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// "Was the last observation at/below the max?" per (watch, key), for
/// crossing-based urgent alerts.
@DataClassName('ThresholdStateRow')
class ThresholdStates extends Table {
  TextColumn get watchId => text().references(Watches, #id, onDelete: KeyAction.cascade)();
  TextColumn get comparabilityKey => text().withLength(min: 1, max: 4000)();
  BoolColumn get atOrBelow => boolean()();
  IntColumn get thresholdMinor => integer()();
  TextColumn get thresholdCurrency => text().withLength(min: 3, max: 3)();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {watchId, comparabilityKey};
}

/// Notification settings of one profile. Contact details (e-mail, chat id)
/// are never stored here; they live on the notification host.
@DataClassName('NotificationPrefsRow')
class NotificationPrefs extends Table {
  TextColumn get profileId => text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  BoolColumn get systemEnabled => boolean().withDefault(const Constant(true))();
  BoolColumn get telegramEnabled => boolean().withDefault(const Constant(false))();
  BoolColumn get emailEnabled => boolean().withDefault(const Constant(false))();

  /// Minutes after local midnight; both null means no quiet hours.
  IntColumn get quietFromMinute => integer().nullable()();
  IntColumn get quietToMinute => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {profileId};
}

/// Calls made to each provider per UTC day (core `QuotaStore`).
@DataClassName('ProviderUsageRow')
class ProviderUsage extends Table {
  TextColumn get providerId => text().withLength(min: 2, max: 32)();
  TextColumn get utcDay => text().withLength(min: 10, max: 10)();
  IntColumn get calls => integer()();

  @override
  Set<Column> get primaryKey => {providerId, utcDay};
}

/// Local changes waiting to be sent to the cloud mirror. One row per entity;
/// a later change replaces the earlier one.
@DataClassName('SyncQueueRow')
class SyncQueue extends Table {
  TextColumn get entity => textEnum<SyncEntity>()();
  TextColumn get entityId => text()();
  TextColumn get profileId => text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get operation => textEnum<SyncOperation>()();
  DateTimeColumn get changedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {entity, entityId};
}

/// Small device-local facts such as the last monitor run. Never secrets.
@DataClassName('DeviceStateRow')
class DeviceState extends Table {
  TextColumn get key => text().withLength(min: 1, max: 64)();
  TextColumn get value => text().withLength(max: 2000)();

  @override
  Set<Column> get primaryKey => {key};
}

/// Outgoing notifications; idempotent per (alert key, channel).
@DataClassName('DeliveryRow')
@TableIndex(name: 'deliveries_watch_time', columns: {#watchId, #createdAt})
class NotificationDeliveries extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get watchId => text().references(Watches, #id, onDelete: KeyAction.cascade)();
  TextColumn get observationId => text().nullable().references(PriceObservations, #id, onDelete: KeyAction.setNull)();
  TextColumn get kind => textEnum<AlertKind>()();
  TextColumn get channel => textEnum<NotificationChannel>()();
  TextColumn get idempotencyKey => text().withLength(min: 1, max: 4200)();
  TextColumn get status => textEnum<DeliveryStatus>()();

  /// Other dates that fired in the same check ("+3 more dates").
  IntColumn get extraDates => integer().withDefault(const Constant(0))();
  IntColumn get previousMinor => integer().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();

  /// Stable code only; never upstream messages, addresses or tokens.
  TextColumn get lastErrorCode => text().withLength(max: 64).nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get sentAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {idempotencyKey, channel},
  ];
}

/// Reference data for search suggestions (PLAN 2.7); import source must
/// have a licence that permits redistribution.
@DataClassName('AirportRow')
@TableIndex(name: 'airports_city', columns: {#cityIata})
@TableIndex(name: 'airports_country', columns: {#countryCode})
class Airports extends Table {
  TextColumn get iata => text().withLength(min: 3, max: 3)();
  TextColumn get cityIata => text().withLength(min: 3, max: 3).nullable()();
  TextColumn get countryCode => text().withLength(min: 2, max: 2)();
  TextColumn get nameEn => text().withLength(min: 1, max: 120)();
  TextColumn get nameUk => text().withLength(min: 1, max: 120).nullable()();
  TextColumn get cityEn => text().withLength(min: 1, max: 120)();
  TextColumn get cityUk => text().withLength(min: 1, max: 120).nullable()();

  /// IANA zone, e.g. `Europe/Kyiv`.
  TextColumn get timeZone => text().withLength(max: 64).nullable()();

  @override
  Set<Column> get primaryKey => {iata};
}

@DataClassName('RateSnapshotRow')
class ExchangeRateSnapshots extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get source => text().withLength(min: 2, max: 16)();
  TextColumn get rateDate => text().withLength(min: 10, max: 10)();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {source, rateDate},
  ];
}

/// UAH per one unit of [currency], stored as an exact fraction.
@DataClassName('RateRow')
class ExchangeRates extends Table {
  IntColumn get snapshotId => integer().references(ExchangeRateSnapshots, #id, onDelete: KeyAction.cascade)();
  TextColumn get currency => text().withLength(min: 3, max: 3)();
  TextColumn get numerator => text().withLength(min: 1, max: 80)();
  TextColumn get denominator => text().withLength(min: 1, max: 80)();

  @override
  Set<Column> get primaryKey => {snapshotId, currency};
}
