import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'app_controller.dart';
import 'app_services.dart';

/// Gives widgets access to the controller; rebuilds them when it changes.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({super.key, required AppController controller, required super.child}) : super(notifier: controller);

  static AppController of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Without subscribing, for callbacks.
  static AppController read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

extension AppContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  AppController get app => AppScope.of(this);
  AppServices get services => AppScope.read(this).services;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}
