import 'dart:convert';
import 'dart:io';

import 'package:air_monitor/app/app.dart';
import 'package:air_monitor/app/provider_setup.dart';
import 'package:air_monitor/infrastructure/account/loopback_receiver.dart';
import 'package:air_monitor/infrastructure/storage/data_export.dart';
import 'package:air_monitor/infrastructure/storage/local_storage.dart';
import 'package:air_monitor/l10n/app_localizations.dart';
import 'package:air_monitor/ui/format.dart';
import 'package:air_monitor/ui/links.dart';
import 'package:air_monitor/ui/money_input.dart';
import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('uk');
    await initializeDateFormatting('en');
  });

  testWidgets('first run explains the app, then opens the search', (tester) async {
    final app = (await tester.runAsync(createTestApp))!;
    await tester.showApp(app, welcomeSeen: false);
    expect(find.text('Стежте за цінами на авіаквитки'), findsOneWidget);
    await tester.tap(find.text('Почати пошук'));
    await tester.settle();
    expect(find.byKey(const Key('search')), findsOneWidget);
    expect(await tester.runAsync(() => app.services.device.read(DeviceStateRepository.welcomeSeen)), '1');
    await tester.close(app);
  });

  testWidgets('incomplete form says what is missing', (tester) async {
    final app = (await tester.runAsync(createTestApp))!;
    await tester.showApp(app);
    await tester.tap(find.byKey(const Key('search')));
    await tester.settle();
    expect(find.text('Вкажіть, звідки й куди летите'), findsOneWidget);
    await tester.close(app);
  });

  for (final (name, size) in [('wide', const Size(1280, 900)), ('phone', const Size(400, 860))]) {
    testWidgets('demo search end to end on a $name screen', (tester) async {
      final app = (await tester.runAsync(() => createTestApp(demo: true)))!;
      await tester.showApp(app, size: size);
      expect(find.textContaining('DEMO-збірка'), findsOneWidget);
      await tester.choosePlace('from', 'Краків', 'KRK');
      await tester.choosePlace('to', 'барс', 'BCN');
      await tester.tap(find.byKey(const Key('depart')));
      await tester.settle();
      await tester.tap(find.text('OK'));
      await tester.settle();
      await tester.ensureVisible(find.byKey(const Key('search')));
      await tester.tap(find.byKey(const Key('search')));
      await tester.settle();
      expect(find.text('Краків → Барселона'), findsOneWidget);
      expect(find.text('DEMO'), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.close(app);
    });
  }

  testWidgets('without a price source the app says so and offers sites', (tester) async {
    final app = (await tester.runAsync(createTestApp))!;
    await tester.runAsync(
      () => app.services.watches.create(
        profileId: app.controller.profile.id,
        criteria: sampleCriteria(),
        rule: AlertRule(),
        today: app.services.today,
      ),
    );
    await tester.showApp(app);
    await tester.tap(find.text('Відстеження'));
    await tester.settle();
    await tester.tap(find.text('Краків → Барселона'));
    await tester.settle();
    expect(find.text('Google Flights'), findsOneWidget);
    await tester.tap(find.byKey(const Key('check-now')));
    await tester.settle();
    expect(find.textContaining('Джерело цін ще не налаштоване'), findsOneWidget);
    await tester.close(app);
  });

  testWidgets('manual prices build history and raise an alert', (tester) async {
    final app = (await tester.runAsync(createTestApp))!;
    await tester.runAsync(
      () => app.services.watches.create(
        profileId: app.controller.profile.id,
        criteria: sampleCriteria(),
        rule: AlertRule(urgentMaxTotal: Money.parse('4000', Currency.uah)),
        today: app.services.today,
      ),
    );
    await tester.showApp(app);
    await tester.tap(find.text('Відстеження'));
    await tester.settle();
    await tester.tap(find.text('Краків → Барселона'));
    await tester.settle();
    await tester.tap(find.byKey(const Key('manual-price')));
    await tester.settle();
    await tester.enterText(find.byKey(const Key('manual-amount')), '3 850,50');
    await tester.tap(find.text('Зберегти'));
    await tester.settle();
    expect(find.text('3\u00A0850,50\u00A0₴'), findsWidgets);
    expect(app.channel.sent.single.title, contains('у вашій межі'));
    expect(app.channel.sent.single.title, contains('Краків → Барселона'));
    await tester.close(app);
  });

  testWidgets('language switches at once', (tester) async {
    final app = (await tester.runAsync(createTestApp))!;
    await tester.showApp(app);
    await tester.tap(find.text('Налаштування'));
    await tester.settle();
    await tester.tap(find.text('English'));
    await tester.settle();
    expect(find.text('Settings'), findsWidgets);
    await tester.close(app);
  });

  testWidgets('storage problem never implies data loss', (tester) async {
    await tester.pumpWidget(
      StorageProblemApp(problem: StorageProblem.keyMissing, locale: const Locale('uk'), onRetry: () {}, onReset: () {}),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Нічого не видалено'), findsOneWidget);
  });

  test('production registry has no demo and accepts only https sources', () {
    expect(buildProviderRegistry(allowDemo: false).providers, isEmpty);
    expect(buildProviderRegistry(allowDemo: false, pricesUrl: 'http://x.example').providers, isEmpty);
    expect(buildProviderRegistry(allowDemo: false, pricesUrl: 'https://x.example').hasLiveProvider, isTrue);
  });

  test('money and typed amounts', () {
    final uk = Formats(lookupAppLocalizations(const Locale('uk')));
    final en = Formats(lookupAppLocalizations(const Locale('en')));
    expect(uk.money(Money.parse('1234567.00', Currency.uah)), '1\u00A0234\u00A0567\u00A0₴');
    expect(en.money(Money.parse('1234.50', Currency.eur)), '€1,234.50');
    expect(parseTypedAmount('4 500', Currency.uah), Money.parse('4500', Currency.uah));
    expect(parseTypedAmount('120,5', Currency.eur), Money.parse('120.50', Currency.eur));
    for (final bad in ['', '0', '-5', '1.234.5', 'abc', '1,234,567']) {
      expect(parseTypedAmount(bad, Currency.eur), isNull, reason: bad);
    }
  });

  test('only known https sites open', () {
    expect(SiteLinks.isAllowed(Uri.parse('https://www.aviasales.com/search/x')), isTrue);
    expect(SiteLinks.isAllowed(Uri.parse('https://www.ryanair.com/')), isTrue);
    for (final bad in [
      'http://www.aviasales.com/',
      'https://www.aviasales.com.evil.example/',
      'https://user@www.aviasales.com/',
      'https://www.aviasales.com:8443/',
      'javascript:alert(1)',
    ]) {
      expect(SiteLinks.isAllowed(Uri.parse(bad)), isFalse, reason: bad);
    }
  });

  testWidgets('a round trip to a whole city shows two separate tickets with their age', (tester) async {
    final app = (await tester.runAsync(() => createTestApp(prices: true)))!;
    await tester.showApp(app);
    await tester.choosePlace('from', 'Краків', 'KRK');
    await tester.choosePlace('to', 'Лондон', 'LON');
    await tester.tap(find.text('Туди й назад'));
    await tester.settle();
    await tester.tap(find.byKey(const Key('depart')));
    await tester.settle();
    await tester.tap(find.text('25').last);
    await tester.tap(find.text('OK'));
    await tester.settle();
    await tester.tap(find.byKey(const Key('return')));
    await tester.settle();
    await tester.tap(find.text('31').last);
    await tester.tap(find.text('OK'));
    await tester.settle();
    await tester.ensureVisible(find.byKey(const Key('search')));
    await tester.tap(find.byKey(const Key('search')));
    await tester.settle();
    expect(find.text('1\u00A0860\u00A0₴'), findsOneWidget);
    expect(find.text('Два окремі квитки'), findsOneWidget);
    expect(find.text('Знайдено 5 годин тому'), findsOneWidget);
    expect(find.text('Краків → Лондон'), findsWidgets);
    expect(find.textContaining('YY'), findsNothing);
    await tester.close(app);
  });

  test('sign-in receiver takes one code from the callback path only', () async {
    HttpOverrides.global = null; // the test binding fakes HTTP by default
    final receiver = await LoopbackReceiver.bind(port: 0);
    final code = receiver.waitForCode();
    final client = HttpClient();
    Future<int> get(String path) async =>
        (await (await client.getUrl(Uri.parse('http://127.0.0.1:${receiver.boundPort}$path'))).close()).statusCode;
    expect(await get('/favicon.ico'), 404);
    expect(await get('/callback?code=abc'), 200);
    expect(await code, 'abc');
    client.close(force: true);
    await receiver.close();
  });

  test('export contains watches but no internal ids', () async {
    final app = await createTestApp();
    await app.services.watches.create(
      profileId: app.controller.profile.id,
      criteria: sampleCriteria(),
      rule: AlertRule(),
      today: app.services.today,
    );
    final dir = await Directory.systemTemp.createTemp('air_monitor_export_');
    final path = await exportProfile(app.services, app.controller.profile.id, directory: dir);
    final text = await File(path).readAsString();
    expect((jsonDecode(text) as Map)['watches'], hasLength(1));
    expect(text, isNot(contains(app.controller.profile.id)));
    await app.services.database.close();
    await dir.delete(recursive: true);
  });

  test('an unreadable database is set aside, not deleted', () async {
    final dir = await Directory.systemTemp.createTemp('air_monitor_reset_');
    await File('${dir.path}${Platform.pathSeparator}$databaseFileName').writeAsString('x');
    final keys = _MemoryKeys()..key = DatabaseKey.generate();
    await setAsideUnreadableStorage(directory: dir, keyStore: keys);
    final names = dir.listSync().map((f) => f.uri.pathSegments.last).toList();
    expect(names.single, startsWith('$databaseFileName.unreadable-'));
    expect(keys.key, isNull);
    await dir.delete(recursive: true);
  });
}

final class _MemoryKeys implements DatabaseKeyStore {
  DatabaseKey? key;

  @override
  Future<DatabaseKey?> read() async => key;

  @override
  Future<void> write(DatabaseKey value) async => key = value;

  @override
  Future<void> delete() async => key = null;
}
