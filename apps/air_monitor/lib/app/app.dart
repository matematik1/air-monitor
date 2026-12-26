import 'dart:async';

import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:material_ui/material_ui.dart';

import '../features/watches/watch_detail_screen.dart';
import '../features/welcome/welcome_screen.dart';
import '../infrastructure/storage/local_storage.dart';
import '../l10n/app_localizations.dart';
import '../ui/widgets.dart';
import 'app_controller.dart';
import 'app_scope.dart';
import 'shell.dart';
import 'theme.dart';

MaterialApp _materialApp({required Widget home, Locale? locale, GlobalKey<NavigatorState>? navigator}) => MaterialApp(
  navigatorKey: navigator,
  onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
  debugShowCheckedModeBanner: false,
  theme: AppTheme.light(),
  darkTheme: AppTheme.dark(),
  themeMode: ThemeMode.dark,
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  // material_ui ships its own Material/Cupertino/Widgets delegates.
  localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
  home: home,
);

class AirMonitorApp extends StatefulWidget {
  const AirMonitorApp({super.key, required this.controller, this.navigatorKey, this.welcomeSeen = true});

  final AppController controller;
  final GlobalKey<NavigatorState>? navigatorKey;
  final bool welcomeSeen;

  @override
  State<AirMonitorApp> createState() => _AirMonitorAppState();
}

class _AirMonitorAppState extends State<AirMonitorApp> {
  late bool _welcomeSeen = widget.welcomeSeen;
  late final _navigator = widget.navigatorKey ?? GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) => AppScope(
    controller: widget.controller,
    child: ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => _materialApp(
        navigator: _navigator,
        locale: Locale(widget.controller.profile.locale),
        home: _welcomeSeen
            ? const AppShell()
            : WelcomeScreen(
                onStart: () {
                  setState(() => _welcomeSeen = true);
                  unawaited(widget.controller.services.device.write(DeviceStateRepository.welcomeSeen, '1'));
                },
              ),
      ),
    ),
  );
}

/// Opens a watch from a tapped notification.
void openWatch(GlobalKey<NavigatorState> navigator, String watchId) =>
    navigator.currentState?.push(MaterialPageRoute<void>(builder: (_) => WatchDetailScreen(watchId: watchId)));

/// Shown instead of the app when local data cannot be opened.
class StorageProblemApp extends StatelessWidget {
  const StorageProblemApp({
    super.key,
    required this.problem,
    required this.onRetry,
    required this.onReset,
    this.locale,
  });

  final StorageProblem problem;
  final VoidCallback onRetry;
  final VoidCallback onReset;
  final Locale? locale;

  @override
  Widget build(BuildContext context) => _materialApp(
    locale: locale,
    home: Builder(
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return Scaffold(
          body: SafeArea(
            child: EmptyState(
              icon: Icons.lock_outline,
              title: l10n.storageTitle,
              body: switch (problem) {
                StorageProblem.keyMissing => l10n.storageKeyMissing,
                StorageProblem.cannotOpen => l10n.storageCannotOpen,
                StorageProblem.unavailable => l10n.storageUnavailable,
              },
              actions: [
                FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
                if (problem != StorageProblem.unavailable)
                  OutlinedButton(
                    onPressed: () async {
                      final ok = await confirm(
                        context,
                        title: l10n.storageReset,
                        body: l10n.storageResetConfirm,
                        action: l10n.continueAction,
                        destructive: true,
                      );
                      if (ok) onReset();
                    },
                    child: Text(l10n.storageReset),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
