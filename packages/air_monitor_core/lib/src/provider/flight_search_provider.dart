import '../search/search_criteria.dart';
import 'fare_offer.dart';
import 'provider_descriptor.dart';
import 'provider_error.dart';

/// One provider call: validated criteria narrowed to a single date pair.
/// Flexible windows are expanded by the caller, which also enforces quotas.
final class ProviderQuery {
  const ProviderQuery({
    required this.criteria,
    required this.dates,
    required this.requestId,
  });

  final SearchCriteria criteria;
  final DateCombination dates;

  /// Correlation id for logs/idempotency; carries no personal data.
  final String requestId;

  /// Everything that must match for prices to be comparable, before the
  /// itinerary itself is considered.
  String get comparabilitySignature => '${criteria.comparabilitySignature}|${dates.signature}';
}

/// Normalized result of one successful provider call. An empty [offers] list
/// means "no flights found", which is different from a failure.
final class SearchBatch {
  SearchBatch({
    required this.providerId,
    required this.dataKind,
    required this.query,
    required DateTime requestedAt,
    required DateTime receivedAt,
    required List<FareOffer> offers,
    this.rejectedOfferCount = 0,
  })  : requestedAt = requestedAt.toUtc(),
        receivedAt = receivedAt.toUtc(),
        offers = List.unmodifiable(offers);

  final String providerId;
  final ProviderDataKind dataKind;
  final ProviderQuery query;
  final DateTime requestedAt;
  final DateTime receivedAt;
  final List<FareOffer> offers;

  /// Offers dropped by integrity checks (bad link, wrong currency, ...).
  final int rejectedOfferCount;

  bool get isDemo => dataKind == ProviderDataKind.demo;
}

sealed class SearchOutcome {
  const SearchOutcome(this.providerId, this.query);

  final String providerId;
  final ProviderQuery query;
}

final class SearchSuccess extends SearchOutcome {
  SearchSuccess(this.batch) : super(batch.providerId, batch.query);

  final SearchBatch batch;
}

final class SearchFailure extends SearchOutcome {
  const SearchFailure(super.providerId, super.query, this.error);

  final ProviderError error;
}

/// Adapter boundary for every flight-data source. UI never calls this
/// directly; it goes through the search service/registry.
///
/// Implementations must:
/// * use only the access method recorded in [ProviderDescriptor.access];
/// * keep any secret on the server/worker side, never in the client;
/// * never solve CAPTCHAs, log in, rotate proxies or evade rate limits;
/// * fetch only fixed, allowlisted hosts (no user-supplied URLs);
/// * return [SearchFailure] for expected failures instead of throwing;
/// * never include upstream messages or credentials in errors.
abstract interface class FlightSearchProvider {
  ProviderDescriptor get descriptor;

  Future<SearchOutcome> search(ProviderQuery query);
}
