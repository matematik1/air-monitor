import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/app_config.dart';
import 'app/provider_setup.dart';
import 'infrastructure/storage/local_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final deviceLanguage = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  final storage = await openLocalStorage(locale: deviceLanguage);
  runApp(AirMonitorApp(
    registry: buildProviderRegistry(allowDemo: AppConfig.allowDemo),
    storage: storage,
  ));
}
