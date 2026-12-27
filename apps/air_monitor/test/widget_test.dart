import 'dart:convert';
import 'dart:io';

import 'package:air_monitor/app/app.dart';
import 'package:air_monitor/app/provider_setup.dart';
import 'package:air_monitor/infrastructure/account/loopback_receiver.dart';
import 'package:air_monitor/infrastructure/live/browser_page_loader.dart';
import 'package:air_monitor/infrastructure/storage/data_export.dart';
import 'package:air_monitor/infrastructure/storage/local_storage.dart';
import 'package:air_monitor/l10n/app_localizations.dart';
import 'package:air_monitor/ui/format.dart';
import 'package:air_monitor/ui/links.dart';
import 'package:air_monitor/ui/money_input.dart';
import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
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
    await tester.tap(find.text('OK'));
    await tester.settle();
    await tester.tap(find.byKey(const Key('return')));
    await tester.settle();
    await tester.tap(find.text('OK'));
    await tester.settle();
    await tester.ensureVisible(find.byKey(const Key('search')));
    await tester.tap(find.byKey(const Key('search')));
    await tester.settle();
    expect(find.text('2\u00A0794\u00A0₴'), findsOneWidget);
    expect(find.text('Два окремі квитки'), findsOneWidget);
    expect(find.text('Знайдено 5 годин тому'), findsWidgets);
    expect(find.textContaining('Wizz Air, Ryanair'), findsOneWidget);
    await tester.close(app);
  });

  Future<void> searchBarcelona(WidgetTester tester, {bool flexible = false}) async {
    await tester.choosePlace('from', 'Краків', 'KRK');
    await tester.choosePlace('to', 'Барселона', 'BCN');
    await tester.tap(find.byKey(const Key('depart')));
    await tester.settle();
    await tester.tap(find.text('OK'));
    await tester.settle();
    if (flexible) {
      await tester.tap(find.text('±2'));
      await tester.settle();
    }
    await tester.ensureVisible(find.byKey(const Key('search')));
    await tester.tap(find.byKey(const Key('search')));
    await tester.settle();
  }

  testWidgets('the live price comes first and hides what others found for that day', (tester) async {
    final live = FakeLive();
    final app = (await tester.runAsync(() => createTestApp(prices: true, live: live)))!;
    await tester.showApp(app);
    await searchBarcelona(tester);
    expect(live.asked, ['2027-01-24']);
    expect(find.text('Ціна зараз на Google Flights'), findsOneWidget);
    expect(find.text('1\u00A0990\u00A0₴'), findsOneWidget);
    expect(find.text('Wizz Air · W6 2003'), findsOneWidget);
    expect(find.text('1\u00A0864\u00A0₴'), findsNothing);
    expect(find.text('Знайдено раніше на Aviasales'), findsNothing);
    await tester.close(app);
  });

  testWidgets('a chosen flight gets its own watch', (tester) async {
    final app = (await tester.runAsync(() => createTestApp(live: FakeLive())))!;
    await tester.showApp(app, size: const Size(1200, 1600));
    await searchBarcelona(tester, flexible: true);
    await tester.tap(find.text('Стежити за цим рейсом').last);
    await tester.settle();
    expect(find.text('LOT Polish Airlines LO 441 + LO 600'), findsOneWidget);
    final watch = (await tester.runAsync(() => app.services.watches.listForProfile(app.controller.profile.id)))!.single;
    expect((watch.flight?.code, watch.criteria.outbound.flexDays), ('LO441-LO600', 0));
    // The cheaper Wizz Air flight of that day is not this watch's price.
    expect(find.text('3\u00A0120\u00A0₴'), findsWidgets);
    expect(find.text('1\u00A0990\u00A0₴'), findsNothing);
    await tester.close(app);
  });

  testWidgets('an earlier price of another day can be checked now', (tester) async {
    final live = FakeLive();
    final app = (await tester.runAsync(() => createTestApp(prices: true, live: live)))!;
    await tester.showApp(app, size: const Size(1200, 2600));
    await searchBarcelona(tester, flexible: true);
    expect(find.text('930\u00A0₴'), findsOneWidget);
    await tester.tap(find.text('Перевірити зараз').first);
    await tester.settle();
    expect(live.asked.last, '2027-01-25');
    expect(find.textContaining('Цього рейсу зараз немає. Найдешевший: 1\u00A0990\u00A0₴, Wizz Air'), findsOneWidget);
    await tester.close(app);
  });

  testWidgets('a live price stops being "now" after ten minutes', (tester) async {
    var now = testNow;
    final app = (await tester.runAsync(() => createTestApp(live: FakeLive(), clock: () => now)))!;
    await tester.showApp(app);
    await searchBarcelona(tester);
    expect(find.text('Ціна зараз на Google Flights'), findsOneWidget);
    now = testNow.add(const Duration(minutes: 12));
    await tester.pump(const Duration(minutes: 1));
    expect(find.text('Ціна зараз на Google Flights'), findsNothing);
    expect(find.text('Перевірено 12 хвилин тому'), findsWidgets);
    expect(find.text('Оновити'), findsOneWidget);
    await tester.close(app);
  });

  testWidgets('the filter for direct flights stays reachable', (tester) async {
    final app = (await tester.runAsync(() => createTestApp(live: FakeLive()..onlyWithStops = true)))!;
    await tester.showApp(app);
    await searchBarcelona(tester);
    await tester.tap(find.text('Лише прямі'));
    await tester.settle();
    expect(find.text('Прямих рейсів на ці дати немає.'), findsOneWidget);
    await tester.tap(find.text('Показати всі'));
    await tester.settle();
    expect(find.text('3\u00A0120\u00A0₴'), findsOneWidget);
    await tester.close(app);
  });

  testWidgets('only the user answers the cookie question of Google', (tester) async {
    final live = FakeLive()..problem = LiveProblem.consentNeeded;
    final app = (await tester.runAsync(() => createTestApp(prices: true, live: live)))!;
    await tester.showApp(app);
    await searchBarcelona(tester);
    expect(find.text('Відповісти'), findsOneWidget);
    // Prices found earlier stay available.
    expect(find.text('1\u00A0864\u00A0₴'), findsOneWidget);
    await tester.close(app);
  });

  testWidgets('a watch stores the live price', (tester) async {
    final app = (await tester.runAsync(() => createTestApp(live: FakeLive())))!;
    await tester.runAsync(
      () => app.services.watches.create(
        profileId: app.controller.profile.id,
        criteria: sampleCriteria(),
        rule: AlertRule(urgentMaxTotal: Money.parse('2000', Currency.uah)),
        today: app.services.today,
      ),
    );
    await tester.showApp(app);
    await tester.tap(find.text('Відстеження'));
    await tester.settle();
    await tester.tap(find.text('Краків → Барселона'));
    await tester.settle();
    await tester.tap(find.byKey(const Key('check-now')));
    await tester.settle();
    expect(find.text('Готово: це поточна ціна'), findsOneWidget);
    expect(find.text('1\u00A0990\u00A0₴'), findsWidgets);
    expect(app.channel.sent, hasLength(1));
    await tester.close(app);
  });

  test('the built-in browser stays on the pages Google leaves open', () {
    for (final ok in [
      'https://www.google.com/travel/flights?tfs=x',
      'https://consent.google.com/ml?continue=x',
      'about:blank',
    ]) {
      expect(BrowserRules.isAllowed(ok), isTrue, reason: ok);
    }
    for (final bad in [
      'https://www.google.com/travel/flights/search?tfs=x',
      'https://www.google.com/travel/flights/booking',
      'https://www.google.com/search?q=x',
      'http://www.google.com/travel/flights',
      'https://www.google.com.evil.example/travel/flights',
      'https://user@www.google.com/travel/flights',
      'file:///C:/x',
    ]) {
      expect(BrowserRules.isAllowed(bad), isFalse, reason: bad);
    }
  });

  test('page data is read the same way on both systems', () {
    const inner = '{"url":"https://www.google.com/travel/flights?tfs=x","data":"[null,null]"}';
    for (final value in [inner, jsonEncode(inner)]) {
      expect(BrowserPageLoader.decode(value)?.data, '[null,null]');
    }
    expect(BrowserPageLoader.decode('""'), isNull);
    expect(BrowserPageLoader.decode('null'), isNull);
    expect(BrowserPageLoader.decode('{"url":"about:blank","data":null}'), isNull);
  });

  test('data that arrives after the page has finished is still taken', () async {
    final page = Uri.parse('https://www.google.com/travel/flights?tfs=x');
    Future<LoadedPage> wait(LoadedPage? Function(int look) answer) {
      var looks = 0;
      return BrowserPageLoader.waitForData(
        () async => answer(++looks),
        isFinished: () => true,
        isFailed: () => false,
        timeout: const Duration(seconds: 5),
        grace: const Duration(milliseconds: 400),
        poll: const Duration(milliseconds: 5),
      );
    }

    expect((await wait((look) => look < 5 ? null : LoadedPage(page, look < 10 ? null : '[1]'))).data, '[1]');
    expect((await wait((_) => LoadedPage(page, null))).data, isNull);
    final consent = Uri.parse('https://consent.google.com/m');
    expect((await wait((_) => LoadedPage(consent, null))).url, consent);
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
