import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'browser_page_loader.dart';

/// What the built-in browser leaves on the disk. The addresses of the pages
/// it opened hold the user's trips, so they must not outlive the check.
abstract final class BrowserData {
  static const Duration _patience = Duration(seconds: 15);

  static Future<Directory> folder() async =>
      Directory('${(await getApplicationSupportDirectory()).path}${Platform.pathSeparator}browser');

  static Future<void>? _swept;

  /// Once per run, before the first browser opens the files.
  static Future<void> ready() => _swept ??= sweep();

  /// Windows only, before the browser starts: removes what an earlier
  /// version or a crash left behind, or everything when the user asked so
  /// while the browser was still holding its files.
  static Future<void> sweep([Directory? folder]) async {
    if (folder == null && !Platform.isWindows) return;
    try {
      final root = folder ?? await BrowserData.folder();
      final marker = File('${root.path}.wipe');
      if (await marker.exists()) {
        if (await root.exists()) await root.delete(recursive: true);
        await marker.delete();
        return;
      }
      final profile = Directory([root.path, 'EBWebView', 'Default'].join(Platform.pathSeparator));
      if (!await profile.exists()) return;
      await for (final entry in profile.list()) {
        final name = entry.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
        // Cookies (in Network) hold the answer to Google's cookie question.
        if (const {'Network', 'Preferences', 'Secure Preferences'}.contains(name)) continue;
        try {
          await entry.delete(recursive: true);
        } on FileSystemException {
          continue; // still in use; gone after the next start
        }
      }
    } on Exception {
      // Tried again on the next start.
    }
  }

  /// Removes everything the browser knows, cookies included.
  static Future<void> forget() async {
    if (!Platform.isWindows && !Platform.isAndroid) return;
    try {
      final marker = File('${(await folder()).path}.wipe');
      if (Platform.isWindows) await marker.create(recursive: true);
      final browser = await createBrowser().timeout(_patience);
      await browser.clearLocalStorage().timeout(_patience);
      await browser.clearCache().timeout(_patience);
      if (Platform.isAndroid) await WebViewCookieManager().clearCookies().timeout(_patience);
      // Done for sure; an answer given to Google from now on is to stay.
      if (await marker.exists()) await marker.delete();
    } on Object {
      // On Windows the next start removes the whole folder.
    }
  }
}
