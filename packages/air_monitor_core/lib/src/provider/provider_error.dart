/// Stable, client-safe failure codes. Upstream messages, URLs, stack traces
/// and credentials are never carried in this type.
enum ProviderErrorCode {
  /// No permitted access is configured or the source is switched off.
  unavailable,

  /// Source or our own limiter asked to slow down.
  rateLimited,

  /// Daily/monthly quota for this provider is used up.
  quotaExhausted,

  timeout,

  /// The provider cannot answer these criteria (e.g. no round-trip).
  unsupportedCriteria,

  /// Upstream returned an error or an unparseable/oversized response.
  upstreamError,

  /// Response parsed but failed our integrity checks (e.g. disallowed link).
  responseRejected,

  /// Adapter bug or unexpected exception; details stay in redacted logs.
  internal,
}

final class ProviderError {
  const ProviderError(this.code, {this.retryAfter});

  final ProviderErrorCode code;

  /// Minimum wait before retrying, when the source told us.
  final Duration? retryAfter;

  /// Whether a bounded, backed-off retry may help.
  bool get isRetryable => switch (code) {
        ProviderErrorCode.rateLimited ||
        ProviderErrorCode.timeout ||
        ProviderErrorCode.upstreamError =>
          true,
        ProviderErrorCode.unavailable ||
        ProviderErrorCode.quotaExhausted ||
        ProviderErrorCode.unsupportedCriteria ||
        ProviderErrorCode.responseRejected ||
        ProviderErrorCode.internal =>
          false,
      };

  @override
  String toString() => 'ProviderError(${code.name})';
}
