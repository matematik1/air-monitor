import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:material_ui/material_ui.dart';

import '../features/welcome/welcome_screen.dart';
import '../infrastructure/storage/local_storage.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';

class AirMonitorApp extends StatelessWidget {
  const AirMonitorApp({super.key, required this.registry, this.storage, this.locale});

  final ProviderRegistry registry;

  /// Result of opening the encrypted local database; `null` in widget tests.
  final LocalStorageState? storage;

  /// Forces a locale (tests, future settings); `null` follows the device.
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      // material_ui ships its own Material/Cupertino/Widgets delegates.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: WelcomeScreen(registry: registry, storage: storage),
    );
  }
}
