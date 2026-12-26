import 'dart:async';
import 'dart:convert';
import 'dart:io' show IOException;

import 'package:http/http.dart' as http;

enum HttpProblem { timeout, network, tooLarge, notJson }

final class HttpFailure implements Exception {
  const HttpFailure(this.problem);

  final HttpProblem problem;

  @override
  String toString() => 'HttpFailure(${problem.name})';
}

final class JsonResponse {
  const JsonResponse(this.status, this.body, this.retryAfter);

  final int status;

  /// Decoded JSON, or `null` when the body is empty or not JSON.
  final Object? body;
  final Duration? retryAfter;
}

/// HTTPS client that can only reach the hosts it was created for, never
/// follows redirects and caps time and response size (SSRF guard, T4).
final class RestrictedHttp {
  RestrictedHttp({
    required Set<String> allowedHosts,
    http.Client? client,
    this.timeout = const Duration(seconds: 20),
    this.maxBytes = 1024 * 1024,
    this.userAgent = 'AirMonitor/1.0',
  }) : _hosts = Set.unmodifiable(allowedHosts),
       _client = client ?? http.Client();

  final Set<String> _hosts;
  final http.Client _client;
  final Duration timeout;
  final int maxBytes;
  final String userAgent;

  Future<JsonResponse> getJson(Uri uri) {
    if (uri.scheme != 'https' || uri.userInfo.isNotEmpty || !_hosts.contains(uri.host) || uri.port != 443) {
      throw ArgumentError('Host is not allowed');
    }
    return _get(uri).timeout(timeout, onTimeout: () => throw const HttpFailure(HttpProblem.timeout));
  }

  Future<JsonResponse> _get(Uri uri) async {
    try {
      final request = http.Request('GET', uri)
        ..followRedirects = false
        ..headers['accept'] = 'application/json'
        ..headers['user-agent'] = userAgent;
      final response = await _client.send(request);
      final bytes = <int>[];
      await for (final chunk in response.stream) {
        bytes.addAll(chunk);
        if (bytes.length > maxBytes) throw const HttpFailure(HttpProblem.tooLarge);
      }
      Object? body;
      try {
        body = bytes.isEmpty ? null : jsonDecode(utf8.decode(bytes));
      } on FormatException {
        if (response.statusCode == 200) throw const HttpFailure(HttpProblem.notJson);
      }
      final seconds = int.tryParse(response.headers['retry-after'] ?? '');
      return JsonResponse(
        response.statusCode,
        body,
        seconds == null || seconds < 0 ? null : Duration(seconds: seconds),
      );
    } on http.ClientException {
      throw const HttpFailure(HttpProblem.network);
    } on IOException {
      // TLS errors and a connection lost inside the body arrive as they are.
      throw const HttpFailure(HttpProblem.network);
    }
  }

  void close() => _client.close();
}
