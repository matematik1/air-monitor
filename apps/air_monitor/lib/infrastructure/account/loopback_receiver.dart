import 'dart:async';
import 'dart:io';

/// Receives the one-time sign-in code from the browser on this computer.
/// Listens on the loopback interface only and for a single answer.
final class LoopbackReceiver {
  LoopbackReceiver._(this._server);

  /// Fixed because the address must be on the allow list of the auth server.
  static const int port = 43821;
  static const String redirectUrl = 'http://localhost:$port/callback';

  final HttpServer _server;

  static Future<LoopbackReceiver> bind({int port = port}) async =>
      LoopbackReceiver._(await HttpServer.bind(InternetAddress.loopbackIPv4, port));

  int get boundPort => _server.port;

  /// The authorization code, or `null` when the user cancels or takes longer
  /// than [timeout].
  Future<String?> waitForCode({Duration timeout = const Duration(minutes: 5)}) async {
    final result = Completer<String?>();
    final subscription = _server.listen((request) async {
      final uri = request.uri;
      final code = uri.queryParameters['code'];
      // Web pages can call this address too, e.g. as a picture; only a page
      // the browser really went to counts, and only under our own name.
      final from = request.headers.value('sec-fetch-dest');
      final isAnswer =
          request.method == 'GET' &&
          uri.path == '/callback' &&
          const {'localhost', '127.0.0.1'}.contains(request.headers.host) &&
          (from == null || from == 'document') &&
          (code != null || uri.queryParameters.containsKey('error'));
      final ok = isAnswer && code != null && code.isNotEmpty && code.length <= 512;
      request.response
        ..statusCode = isAnswer ? 200 : 404
        ..headers.contentType = ContentType('text', 'html', charset: 'utf-8')
        ..headers.set('cache-control', 'no-store')
        ..headers.set('referrer-policy', 'no-referrer')
        ..write(isAnswer ? _page(ok) : '');
      await request.response.close();
      if (isAnswer && !result.isCompleted) result.complete(ok ? code : null);
    });
    final code = await result.future.timeout(timeout, onTimeout: () => null);
    await subscription.cancel();
    return code;
  }

  Future<void> close() => _server.close(force: true);

  static String _page(bool ok) =>
      '<!doctype html><html lang="uk"><meta charset="utf-8"><title>Air Monitor</title>'
      '<style>body{background:#0B1424;color:#E8EEF6;font:18px system-ui;display:grid;place-items:center;'
      'height:100vh;margin:0;text-align:center}</style>'
      '<p>${ok ? 'Вхід виконано. Поверніться до Air Monitor.<br>Signed in. You can return to Air Monitor.' : 'Вхід скасовано.<br>Sign-in was cancelled.'}</p>';
}
