/// Pure-Dart domain core for Air Monitor.
///
/// Contains no I/O, network access, storage or secrets. Flutter UI, SQLite
/// repositories, Supabase sync and concrete provider adapters depend on this
/// package, never the other way round.
library;

export 'src/alerts/alert_rules.dart';
export 'src/directory/airline_directory.dart';
export 'src/directory/airport_directory.dart';
export 'src/directory/google_flights_link.dart';
export 'src/directory/manual_search_links.dart';
export 'src/history/retention.dart';
export 'src/money/currency.dart';
export 'src/money/exchange_rates.dart';
export 'src/money/money.dart';
export 'src/money/rational.dart';
export 'src/provider/comparability.dart';
export 'src/provider/execution_guard.dart';
export 'src/provider/fare_offer.dart';
export 'src/provider/flight_search_provider.dart';
export 'src/provider/freshness.dart';
export 'src/provider/provider_descriptor.dart';
export 'src/provider/provider_error.dart';
export 'src/provider/provider_registry.dart';
export 'src/provider/seller_link.dart';
export 'src/search/criteria_validator.dart';
export 'src/search/flight_choice.dart';
export 'src/search/passengers.dart';
export 'src/search/place.dart';
export 'src/search/request_throttle.dart';
export 'src/search/search_criteria.dart';
export 'src/search/travel_date.dart';
