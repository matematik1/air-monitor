/// Why a seller deeplink was rejected.
enum SellerLinkProblem {
  malformed,
  tooLong,
  notHttps,
  hasUserInfo,
  nonDefaultPort,
  ipLiteralHost,
  hostNotAllowed,
}

final class InvalidSellerLink implements Exception {
  const InvalidSellerLink(this.problem);

  final SellerLinkProblem problem;

  @override
  String toString() => 'InvalidSellerLink(${problem.name})';
}

/// Validated HTTPS link to the seller's own site. The app only opens these;
/// it never books or pays.
///
/// Adapters must build links only from data the seller supports as URL
/// parameters and must never put personal data in the query string.
final class SellerLink {
  const SellerLink._(this.uri, this.sellerName);

  static const int maxLength = 2048;

  /// Validates [raw] against [allowedHosts] (lower-case registrable domains).
  ///
  /// Throws [InvalidSellerLink] on any problem.
  factory SellerLink.parse(
    String raw, {
    required String sellerName,
    required Set<String> allowedHosts,
  }) {
    if (raw.length > maxLength) {
      throw const InvalidSellerLink(SellerLinkProblem.tooLong);
    }
    final Uri uri;
    try {
      uri = Uri.parse(raw.trim());
    } on FormatException {
      throw const InvalidSellerLink(SellerLinkProblem.malformed);
    }
    if (uri.scheme != 'https') {
      throw const InvalidSellerLink(SellerLinkProblem.notHttps);
    }
    if (uri.host.isEmpty) {
      throw const InvalidSellerLink(SellerLinkProblem.malformed);
    }
    if (uri.userInfo.isNotEmpty) {
      throw const InvalidSellerLink(SellerLinkProblem.hasUserInfo);
    }
    if (uri.hasPort && uri.port != 443) {
      throw const InvalidSellerLink(SellerLinkProblem.nonDefaultPort);
    }
    final host = uri.host.toLowerCase();
    if (_looksLikeIpLiteral(host)) {
      throw const InvalidSellerLink(SellerLinkProblem.ipLiteralHost);
    }
    if (!isHostAllowed(host, allowedHosts)) {
      throw const InvalidSellerLink(SellerLinkProblem.hostNotAllowed);
    }
    return SellerLink._(uri, sellerName);
  }

  final Uri uri;

  /// Human-readable seller, e.g. the airline name.
  final String sellerName;

  String get host => uri.host.toLowerCase();

  /// True if [host] equals an allowed domain or is a subdomain of one.
  /// Suffix tricks such as `evilairline.com` for `airline.com` are rejected.
  static bool isHostAllowed(String host, Set<String> allowedHosts) {
    final normalized = host.toLowerCase();
    for (final allowed in allowedHosts) {
      if (normalized == allowed || normalized.endsWith('.$allowed')) return true;
    }
    return false;
  }

  static final RegExp _ipv4 = RegExp(r'^\d{1,3}(\.\d{1,3}){3}$');

  static bool _looksLikeIpLiteral(String host) =>
      _ipv4.hasMatch(host) || host.contains(':') || host.startsWith('[');

  @override
  bool operator ==(Object other) => other is SellerLink && other.uri == uri;

  @override
  int get hashCode => uri.hashCode;

  @override
  String toString() => 'SellerLink($host)';
}
