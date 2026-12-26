import 'package:air_monitor/app/app.dart';
import 'package:air_monitor/app/provider_setup.dart';
import 'package:air_monitor/infrastructure/storage/local_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('production build says no live source and shows no demo banner', (tester) async {
    final registry = buildProviderRegistry(allowDemo: false);
    await tester.pumpWidget(AirMonitorApp(registry: registry, locale: const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text('Air Monitor'), findsOneWidget);
    expect(find.textContaining('No real price source is connected yet'), findsOneWidget);
    expect(find.textContaining('DEMO build'), findsNothing);
  });

  testWidgets('Ukrainian locale is supported', (tester) async {
    final registry = buildProviderRegistry(allowDemo: false);
    await tester.pumpWidget(AirMonitorApp(registry: registry, locale: const Locale('uk')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Жодне реальне джерело цін ще не підключене'), findsOneWidget);
    expect(find.text('Бета'), findsOneWidget);
  });

  testWidgets('demo build is clearly labelled and still has no live source', (tester) async {
    final registry = buildProviderRegistry(allowDemo: true);
    await tester.pumpWidget(AirMonitorApp(registry: registry, locale: const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.textContaining('DEMO build'), findsOneWidget);
    expect(find.textContaining('No real price source is connected yet'), findsOneWidget);
  });

  testWidgets('storage problem is shown without implying data loss', (tester) async {
    await tester.pumpWidget(AirMonitorApp(
      registry: buildProviderRegistry(allowDemo: false),
      storage: const StorageUnavailable(StorageProblem.keyMissing),
      locale: const Locale('uk'),
    ));
    await tester.pumpAndSettle();

    expect(find.textContaining('Ключ шифрування локальних даних не знайдено'), findsOneWidget);
    expect(find.textContaining('Нічого не видалено'), findsOneWidget);
  });

  testWidgets('uses the dark theme by default', (tester) async {
    await tester.pumpWidget(AirMonitorApp(registry: buildProviderRegistry(allowDemo: false)));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(Scaffold));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
