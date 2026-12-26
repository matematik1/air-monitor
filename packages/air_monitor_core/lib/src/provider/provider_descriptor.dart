import '../search/place.dart';
import '../search/search_criteria.dart';

/// Whether a provider returns real seller prices or synthetic fixtures.
enum ProviderDataKind {
  /// Real fares from a source with documented permission. User-facing.
  live,

  /// Synthetic data for development/demo only. Never shown as a real price.
  demo,

  /// A price the user saw on the seller's site and typed in.
  manual,
}

/// Where a real price sits between "bookable now" and "seen some time ago".
enum PriceNature {
  /// Quoted by the seller for this very request.
  liveQuote,

  /// Found earlier by other people's searches and served from a cache.
  /// Never proof that the fare can still be bought at this price.
  cachedObservation,

  /// Typed in by the user after checking the seller's site.
  userReported,
}

/// What one offer stands for when prices are compared over time.
enum PriceGranularity {
  /// A specific itinerary; compare only the same flights.
  itinerary,

  /// The cheapest known fare for the route, dates and number of stops. Used
  /// for cached sources, whose exact flight changes between checks.
  cheapestForDates,
}

/// How access to a live source was permitted.
enum AccessMethod {
  /// Official API with credentials/terms that allow this use.
  officialApi,

  /// Licensed or partner feed with an explicit agreement.
  licensedFeed,

  /// Public page/endpoint whose terms explicitly allow automated reading.
  permittedPublicPage,
}

/// Evidence that a live provider's terms were checked (AGENTS.md rule 2).
final class AccessVerification {
  AccessVerification({
    required this.method,
    required this.termsUrl,
    required this.verifiedOn,
    required this.summary,
  }) {
    if (termsUrl.scheme != 'https' || termsUrl.host.isEmpty) {
      throw ArgumentError.value(termsUrl, 'termsUrl', 'Must be an https URL');
    }
    if (summary.trim().isEmpty) {
      throw ArgumentError.value(summary, 'summary', 'Must not be empty');
    }
  }

  final AccessMethod method;

  /// Official terms/developer page that permits this access method.
  final Uri termsUrl;

  /// When the terms were last checked (UTC date).
  final DateTime verifiedOn;

  /// Short note: quotas, attribution, restrictions.
  final String summary;
}

/// What criteria a provider can answer. Unsupported criteria make the
/// provider ineligible; they are never silently altered to fit.
final class ProviderCapabilities {
  const ProviderCapabilities({
    required this.supportsRoundTrip,
    required this.maxPassengers,
    required this.cabins,
    required this.supportsChildren,
    required this.supportsInfants,
    this.markets,
    this.supportsCityCodes = false,
  });

  final bool supportsRoundTrip;
  final int maxPassengers;
  final Set<CabinClass> cabins;
  final bool supportsChildren;
  final bool supportsInfants;

  /// Point-of-sale markets served; `null` means any.
  final Set<MarketCode>? markets;

  /// Whether city codes (e.g. `LON`) are accepted, not only airports.
  final bool supportsCityCodes;
}

/// Static description of a provider adapter.
final class ProviderDescriptor {
  ProviderDescriptor({
    required this.id,
    required this.displayName,
    required this.kind,
    required this.capabilities,
    required Set<String> sellerHosts,
    this.access,
    this.manualSearchUrl,
    this.priceNature = PriceNature.liveQuote,
    this.granularity = PriceGranularity.itinerary,
  }) : sellerHosts = Set.unmodifiable(sellerHosts.map(_normalizeHost)) {
    if (!_idPattern.hasMatch(id)) {
      throw ArgumentError.value(id, 'id', 'Expected [a-z0-9_-]{2,32}');
    }
    if (kind == ProviderDataKind.live && access == null) {
      throw ArgumentError(
        'Live provider "$id" must document its permitted access method',
      );
    }
    final manual = manualSearchUrl;
    if (manual != null && (manual.scheme != 'https' || manual.host.isEmpty)) {
      throw ArgumentError.value(manual, 'manualSearchUrl', 'Must be https');
    }
  }

  static final RegExp _idPattern = RegExp(r'^[a-z0-9_-]{2,32}$');
  static final RegExp _hostPattern =
      RegExp(r'^(?=.{1,253}$)([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$');

  static String _normalizeHost(String host) {
    final normalized = host.trim().toLowerCase();
    if (!_hostPattern.hasMatch(normalized)) {
      throw ArgumentError.value(host, 'sellerHosts', 'Not a domain name');
    }
    return normalized;
  }

  final String id;
  final String displayName;
  final ProviderDataKind kind;
  final ProviderCapabilities capabilities;

  /// Registrable domains seller deeplinks may point to. A link host must be
  /// equal to one of these or a subdomain of one.
  final Set<String> sellerHosts;

  /// Required for [ProviderDataKind.live].
  final AccessVerification? access;

  /// Official page where the user can search manually when automation is
  /// unavailable for this source.
  final Uri? manualSearchUrl;

  final PriceNature priceNature;
  final PriceGranularity granularity;

  bool get isDemo => kind == ProviderDataKind.demo;
}
