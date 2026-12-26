import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/app_scope.dart';

/// Opens seller and airline sites in the user's browser. Only HTTPS links to
/// known hosts are opened (PLAN 6.11).
abstract final class SiteLinks {
  static final Set<String> _hosts = {
    ...ManualSearchLinks.hosts,
    ...AirlineDirectory.hosts,
    't.me',
    'example.com', // synthetic links of the demo source
  };

  static bool isAllowed(Uri uri) =>
      uri.scheme == 'https' && uri.userInfo.isEmpty && uri.port == 443 && _hosts.contains(uri.host.toLowerCase());

  static Future<void> open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final failure = context.l10n.linkFailed;
    var ok = false;
    if (isAllowed(uri)) {
      try {
        ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } on Exception {
        ok = false;
      }
    }
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(failure)));
  }
}
