import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../features/alerts/alerts_screen.dart';
import '../features/search/search_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/watches/watches_screen.dart';
import '../ui/widgets.dart';
import 'app_scope.dart';

/// Main navigation: a rail on wide windows, a bottom bar on phones.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  bool _offeredMove = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.app.isSignedIn && !_offeredMove) {
      _offeredMove = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_offerMove()));
    }
  }

  Future<void> _offerMove() async {
    if (!mounted) return;
    final app = AppScope.read(context);
    final count = await app.guestWatchCount();
    if (count == 0 || !mounted) return;
    final l10n = context.l10n;
    final move = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.moveGuestTitle),
        content: Text('${l10n.accountSignedIn(app.account?.email ?? '')}\n\n${l10n.moveGuestBody(count)}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.moveGuestNo)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.moveGuestYes)),
        ],
      ),
    );
    if (move ?? false) await app.moveGuestWatches();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (Icons.search_outlined, Icons.search, l10n.navSearch),
      (Icons.visibility_outlined, Icons.visibility, l10n.navWatches),
      (Icons.notifications_outlined, Icons.notifications, l10n.navAlerts),
      (Icons.settings_outlined, Icons.settings, l10n.navSettings),
    ];
    void select(int i) => setState(() => _index = i);
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final body = SkyBackdrop(
      child: SafeArea(
        child: Column(
          children: [
            if (context.services.registry.allowDemo)
              Container(
                width: double.infinity,
                color: context.colors.tertiary,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Text(
                  l10n.demoBanner,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.colors.onTertiary, fontWeight: FontWeight.w700),
                ),
              ),
            Expanded(
              child: IndexedStack(
                index: _index,
                children: [
                  const SearchScreen(),
                  WatchesScreen(onSearch: () => select(0)),
                  const AlertsScreen(),
                  const SettingsScreen(),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (!wide) {
      return Scaffold(
        body: body,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: select,
          destinations: [
            for (final (icon, selected, label) in items)
              NavigationDestination(icon: Icon(icon), selectedIcon: Icon(selected), label: label),
          ],
        ),
      );
    }
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            backgroundColor: context.colors.surfaceContainerLowest,
            selectedIndex: _index,
            onDestinationSelected: select,
            labelType: NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Image.asset('assets/branding/logo_512.png', width: 40, height: 40, excludeFromSemantics: true),
            ),
            destinations: [
              for (final (icon, selected, label) in items)
                NavigationRailDestination(icon: Icon(icon), selectedIcon: Icon(selected), label: Text(label)),
            ],
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
