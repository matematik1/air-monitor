import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_win_floating/webview_win_floating.dart';

import 'browser_data.dart';

/// Which pages the built-in browser may open.
abstract final class BrowserRules {
  static const String consentHost = 'consent.google.com';

  static bool isAllowed(String url) {
    if (url == 'about:blank') return true;
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https' || uri.userInfo.isNotEmpty || uri.port != 443) return false;
    if (uri.host == consentHost) return true;
    // Only the public result page; "unsupported" and "sorry" are Google's
    // refusals. Nothing else below /travel/flights/ is opened.
    return uri.host == GoogleFlightsLink.host &&
        (uri.path == GoogleFlightsLink.path ||
            uri.path == '${GoogleFlightsLink.path}/unsupported' ||
            uri.path.startsWith('/sorry') ||
            isPassage(url));
  }

  /// A first visit sometimes goes through this page of Google, which returns
  /// to the result page by itself. Blocking it left a blank page.
  static bool isPassage(String? url) {
    final uri = Uri.tryParse(url ?? '');
    if (uri == null || uri.host != GoogleFlightsLink.host || uri.path != '/sgsync') return false;
    final next = uri.queryParameters['url'] ?? '';
    return next.startsWith('https://') && isResultPage(next);
  }

  /// Android also asks about frames inside the page; Windows only ever asks
  /// about the page itself and does not say so reliably.
  static bool mayOpen(NavigationRequest request) =>
      (Platform.isAndroid && !request.isMainFrame) || isAllowed(request.url);

  static bool isResultPage(String? url) {
    final uri = Uri.tryParse(url ?? '');
    return uri != null && uri.host == GoogleFlightsLink.host && uri.path == GoogleFlightsLink.path;
  }
}

/// A browser view of the device under its own name and with its own cookies,
/// separate from the user's browser.
Future<WebViewController> createBrowser({NavigationDelegate? delegate}) async {
  final PlatformWebViewControllerCreationParams params;
  if (Platform.isWindows) {
    await BrowserData.ready();
    params = WindowsWebViewControllerCreationParams(userDataFolder: (await BrowserData.folder()).path);
  } else {
    params = const PlatformWebViewControllerCreationParams();
  }
  final controller = WebViewController.fromPlatformCreationParams(params);
  await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
  if (delegate != null) await controller.setNavigationDelegate(delegate);
  return controller;
}

/// Loads result pages out of sight and hands over the data they carry.
final class BrowserPageLoader implements PageLoader {
  BrowserPageLoader({this.timeout = const Duration(seconds: 75), this.create});

  /// Another browser, for tests.
  final Future<WebViewController> Function()? create;

  /// Slow phones need most of it; without a connection the load fails at once.
  final Duration timeout;

  /// For one call into the browser. Without it a hung browser process would
  /// stop all checks until the app is restarted.
  static const Duration _callTimeout = Duration(seconds: 10);

  Future<WebViewController>? _browser;
  bool _finished = false;
  bool _failed = false;

  /// How long to look for the data after the page has finished loading. A busy
  /// phone reports the end well before the last, largest script is in place.
  static const Duration _grace = Duration(seconds: 20);
  static const Duration _poll = Duration(milliseconds: 500);

  /// Marks the document that is about to be replaced, so its prices cannot
  /// be taken for the answer to the next question.
  static const String _markOld = 'window.airMonitorOld = true;';

  static const String _read = '''
(function () {
  if (window.airMonitorOld) return '';
  var data = null;
  for (var i = 0; i < document.scripts.length; i++) {
    var text = document.scripts[i].textContent;
    if (text.indexOf("key: 'ds:1'") < 0) continue;
    var start = text.indexOf('data:'), end = text.lastIndexOf(', sideChannel');
    if (start < 0 || end < start) continue;
    try {
      var all = JSON.parse(text.slice(start + 5, end));
      data = JSON.stringify([all[2], all[3]]);
    } catch (e) {}
  }
  if (!data && document.readyState != 'complete' && location.pathname == '${GoogleFlightsLink.path}') return '';
  return JSON.stringify({ url: location.href, data: data });
})()''';

  Future<WebViewController> _create() => createBrowser(
    delegate: NavigationDelegate(
      onNavigationRequest: (request) =>
          BrowserRules.mayOpen(request) ? NavigationDecision.navigate : NavigationDecision.prevent,
      // Redirects on the server's side are not always announced before.
      onPageStarted: (url) {
        if (!BrowserRules.isAllowed(url)) _failed = true;
      },
      onPageFinished: (url) => _finished = url != 'about:blank' && !BrowserRules.isPassage(url),
      onWebResourceError: (error) {
        // Windows reports only the page itself and leaves the flag out.
        final url = error.url;
        final isPage = url == null || (url != 'about:blank' && BrowserRules.isAllowed(url));
        if (isPage && (error.isForMainFrame ?? Platform.isWindows)) _failed = true;
      },
    ),
  );

  /// The browser may be busy updating itself; a failed start is not kept.
  Future<WebViewController> _open() async {
    try {
      return await (_browser ??= (create ?? _create)()).timeout(timeout);
    } on Object {
      _browser = null;
      rethrow;
    }
  }

  @override
  Future<LoadedPage> load(Uri page) async {
    if (!BrowserRules.isAllowed(page.toString())) throw ArgumentError.value(page, 'page');
    final browser = await _open();
    var isHealthy = await _quietly(browser.runJavaScript(_markOld));
    _finished = false;
    _failed = false;
    try {
      await browser.loadRequest(page).timeout(_callTimeout);
      return await waitForData(
        () => _look(browser),
        isFinished: () => _finished,
        isFailed: () => _failed,
        timeout: timeout,
      );
    } on TimeoutException {
      // It may still answer small calls while its page is stuck for good.
      isHealthy = false;
      rethrow;
    } finally {
      // Nothing keeps running on the page between checks.
      isHealthy = await _quietly(browser.runJavaScript(_markOld)) && isHealthy;
      isHealthy = await _quietly(browser.loadRequest(Uri.parse('about:blank'))) && isHealthy;
      // Windows keeps the addresses, and so the trips, in a plain file.
      if (Platform.isWindows) isHealthy = await _quietly(browser.clearCache()) && isHealthy;
      // A browser that crashed, hangs or got stuck is replaced before the
      // next page.
      if (!isHealthy) _browser = null;
    }
  }

  /// Looks at the page until it holds the data, turns out to be another page,
  /// or has been complete for a while without any data.
  static Future<LoadedPage> waitForData(
    Future<LoadedPage?> Function() look, {
    required bool Function() isFinished,
    required bool Function() isFailed,
    required Duration timeout,
    Duration grace = _grace,
    Duration poll = _poll,
  }) async {
    final clock = Stopwatch()..start();
    Duration? finishedAt;
    while (clock.elapsed < timeout) {
      await Future<void>.delayed(poll);
      if (isFailed()) throw const SocketException('Page did not load');
      final seen = await look();
      if (seen == null) continue;
      final url = seen.url.toString();
      if (BrowserRules.isPassage(url)) continue;
      if (seen.data != null || !BrowserRules.isResultPage(url)) return seen;
      if (isFinished()) finishedAt ??= clock.elapsed;
      if (finishedAt != null && clock.elapsed - finishedAt > grace) return seen;
    }
    throw TimeoutException('Page did not finish');
  }

  Future<LoadedPage?> _look(WebViewController browser) async {
    Object? value;
    try {
      value = await browser.runJavaScriptReturningResult(_read).timeout(_callTimeout);
    } on Exception {
      return null; // between two documents
    }
    return decode(value);
  }

  /// Android returns a JSON-encoded string, Windows the string itself.
  static LoadedPage? decode(Object? value) {
    var current = value;
    for (var i = 0; i < 2 && current is String; i++) {
      if (current.isEmpty) return null;
      try {
        current = jsonDecode(current);
      } on FormatException {
        return null;
      }
    }
    if (current is! Map) return null;
    final url = Uri.tryParse('${current['url']}');
    final data = current['data'];
    if (url == null || url.scheme != 'https') return null;
    return LoadedPage(url, data is String ? data : null);
  }

  static Future<bool> _quietly(Future<void> action) async {
    try {
      await action.timeout(_callTimeout);
      return true;
    } on Exception {
      return false;
    }
  }
}
