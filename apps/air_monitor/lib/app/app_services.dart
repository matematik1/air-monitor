import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import 'app_config.dart';
import 'provider_setup.dart';

/// Everything the UI and the background worker need, built on one open
/// database. No Flutter widgets here.
final class AppServices {
  AppServices({
    required this.database,
    required this.airports,
    ProviderRegistry? registry,
    ExchangeRateService? rates,
    LivePrices? Function(AppServices services)? live,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now {
    final now = this.clock;
    profiles = ProfileRepository(database, clock: now);
    watches = WatchRepository(database, clock: now);
    observations = ObservationRepository(database, clock: now);
    deliveries = DeliveryRepository(database, clock: now);
    preferences = PreferencesRepository(database, clock: now);
    device = DeviceStateRepository(database);
    this.rates = rates ?? ExchangeRateService(ExchangeRateRepository(database), clock: now);
    this.registry =
        registry ??
        buildProviderRegistry(
          allowDemo: AppConfig.allowDemo,
          pricesUrl: AppConfig.pricesUrl,
          quota: DatabaseQuotaStore(database),
          clock: now,
        );
    search = SearchService(this.registry, clock: now);
    this.live = live?.call(this);
    monitor = MonitorEngine(
      watches: watches,
      observations: observations,
      deliveries: deliveries,
      preferences: preferences,
      search: search,
      rates: this.rates,
      live: this.live,
      clock: now,
    );
    throttle = RequestThrottle(clock: now);
  }

  final AppDatabase database;
  final AirportDirectory airports;
  final DateTime Function() clock;
  late final ProfileRepository profiles;
  late final WatchRepository watches;
  late final ObservationRepository observations;
  late final DeliveryRepository deliveries;
  late final PreferencesRepository preferences;
  late final DeviceStateRepository device;
  late final ExchangeRateService rates;
  late final ProviderRegistry registry;
  late final SearchService search;

  /// Prices right now; `null` where no browser view can run.
  late final LivePrices? live;
  late final MonitorEngine monitor;
  late final RequestThrottle throttle;

  TravelDate get today => TravelDate.fromDateTime(clock());

  static Future<AirportDirectory> loadAirports([AssetBundle? bundle]) async {
    final assets = bundle ?? rootBundle;
    return AirportDirectory.parse(
      airportsTsv: await assets.loadString('assets/data/airports.tsv'),
      countriesTsv: await assets.loadString('assets/data/countries.tsv'),
    );
  }
}
