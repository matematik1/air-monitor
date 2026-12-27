import 'dart:async';

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../app/app_scope.dart';
import '../../infrastructure/live/browser_page_loader.dart';

/// Google's own cookie question. The app only shows it; the user answers.
/// Returns true once Google lets the search page open.
Future<bool> answerGoogleConsent(BuildContext context, SearchCriteria criteria) async {
  final page = GoogleFlightsLink.build(
    criteria,
    DateCombination(criteria.outbound.date, criteria.inbound?.date),
    language: AppScope.read(context).profile.locale,
  );
  return await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => _ConsentScreen(page))) ?? false;
}

class _ConsentScreen extends StatefulWidget {
  const _ConsentScreen(this.page);

  final Uri page;

  @override
  State<_ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<_ConsentScreen> {
  WebViewController? _browser;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    final browser = await createBrowser(
      delegate: NavigationDelegate(
        onNavigationRequest: (request) {
          if (BrowserRules.mayOpen(request)) return NavigationDecision.navigate;
          final uri = Uri.tryParse(request.url);
          // Google's privacy policy and terms open in the user's browser.
          if (uri != null && uri.scheme == 'https' && uri.host == 'policies.google.com') {
            unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
          }
          return NavigationDecision.prevent;
        },
        onPageStarted: (url) {
          if (!BrowserRules.isAllowed(url)) unawaited(_browser?.loadRequest(Uri.parse('about:blank')));
        },
        onPageFinished: (url) {
          if (_done || !mounted || !BrowserRules.isResultPage(url)) return;
          // Already leaving: popping now would close the page below.
          if (ModalRoute.of(context)?.isCurrent != true) return;
          _done = true;
          Navigator.of(context).pop(true);
        },
      ),
    );
    if (!mounted) return;
    setState(() => _browser = browser);
    await browser.loadRequest(widget.page);
  }

  @override
  Widget build(BuildContext context) {
    final browser = _browser;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.liveConsentTitle)),
      body: SafeArea(
        child: browser == null
            ? const Center(child: CircularProgressIndicator())
            : WebViewWidget(controller: browser),
      ),
    );
  }
}
