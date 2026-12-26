// Renders the main screens to PNG for visual review:
//   flutter test test/screens_shot.dart   (folder in the SHOTS environment variable)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:air_monitor/features/watches/manual_price_dialog.dart';
import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

final _out = Platform.environment['SHOTS'] ?? '';

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await loader.load();
}

void main() {
  Future<void> shot(WidgetTester tester, String name) async {
    final view = tester.binding.renderViews.first;
    await tester.runAsync(() async {
      final layer = view.debugLayer! as OffsetLayer;
      final image = await layer.toImage(Offset.zero & tester.view.physicalSize);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_out/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  for (final (tag, size) in [('wide', const Size(1280, 860)), ('phone', const Size(412, 900))]) {
    testWidgets('shots $tag', (tester) async {
      await tester.runAsync(() async {
        await initializeDateFormatting('uk');
        const fonts = r'C:\Windows\Fonts';
        for (final family in ['Segoe UI', 'Roboto', 'MaterialIcons']) {
          await _font(
            family,
            family == 'MaterialIcons'
                ? [r'C:\flutter\bin\cache\artifacts\material_fonts\MaterialIcons-Regular.otf']
                : ['$fonts\\segoeui.ttf', '$fonts\\seguisb.ttf', '$fonts\\segoeuib.ttf'],
          );
        }
      });
      final app = (await tester.runAsync(() => createTestApp(prices: true, live: FakeLive())))!;
      final services = app.services;
      final watch = await tester.runAsync(() async {
        final created = await services.watches.create(
          profileId: app.controller.profile.id,
          criteria: sampleCriteria(),
          rule: AlertRule(urgentMaxTotal: Money.parse('4200', Currency.uah)),
          today: services.today,
        ) as WatchCreated;
        const prices = [5200, 5350, 5100, 4980, 5050, 4700, 4650, 4390, 4120];
        for (var i = 0; i < prices.length; i++) {
          final fare = manualFare(
            watch: created.watch,
            dates: DateCombination(TravelDate(2027, 2, 10)),
            total: Money.parse('${prices[i]}', Currency.uah),
            seller: 'LOT',
            now: testNow.subtract(Duration(days: prices.length - 1 - i, minutes: 40)),
          );
          await services.observations.record(
            profileId: created.watch.profileId,
            watchId: created.watch.id,
            query: fare.query,
            offer: fare.offer,
          );
        }
        await services.monitor.addManualPrice(
          watch: created.watch,
          fare: manualFare(
            watch: created.watch,
            dates: DateCombination(TravelDate(2027, 2, 10)),
            total: Money.parse('4090', Currency.uah),
            seller: 'Ryanair',
            now: testNow,
          ),
        );
        return created.watch;
      });
      expect(watch, isNotNull);
      await tester.showApp(app, size: size, welcomeSeen: false);
      await tester.settle();
      await shot(tester, '$tag-0-welcome');
      await tester.tap(find.text('Почати пошук'));
      await tester.settle();
      await tester.choosePlace('from', 'Краків', 'KRK');
      await tester.choosePlace('to', 'Барселона', 'BCN');
      await tester.tap(find.byKey(const Key('depart')));
      await tester.settle();
      await shot(tester, '$tag-1-date');
      await tester.tap(find.text('OK'));
      await tester.settle();
      await tester.tap(find.text('±2'));
      await tester.settle();
      await shot(tester, '$tag-2-form');
      await tester.ensureVisible(find.byKey(const Key('search')));
      await tester.tap(find.byKey(const Key('search')));
      await tester.settle();
      await shot(tester, '$tag-3-results');
      if (tag == 'phone') {
        await tester.tap(find.byType(BackButton).last);
        await tester.settle();
      }
      await tester.tap(find.byKey(const Key('to')));
      await tester.settle();
      await tester.enterText(find.byKey(const Key('place-input')), 'лондон');
      await tester.settle();
      await shot(tester, '$tag-3a-place');
      await tester.tap(find.text('LON'));
      await tester.settle();
      await tester.tap(find.text('Туди й назад'));
      await tester.settle();
      await tester.tap(find.byKey(const Key('return')));
      await tester.settle();
      await tester.tap(find.text('17').last);
      await tester.tap(find.text('OK'));
      await tester.settle();
      await tester.ensureVisible(find.byKey(const Key('search')));
      await tester.tap(find.byKey(const Key('search')));
      await tester.settle();
      await shot(tester, '$tag-3b-round');
      if (tag == 'phone') {
        await tester.tap(find.byType(BackButton).last);
        await tester.settle();
      }
      await tester.tap(find.text('Відстеження').first);
      await tester.settle();
      await shot(tester, '$tag-4-watches');
      await tester.tap(find.text('Краків → Барселона').last);
      await tester.settle();
      await shot(tester, '$tag-5-detail');
      await tester.tap(find.byType(BackButton).last);
      await tester.settle();
      await tester.tap(find.text('Сповіщення').first);
      await tester.settle();
      await shot(tester, '$tag-6-alerts');
      await tester.tap(find.text('Налаштування').first);
      await tester.settle();
      await shot(tester, '$tag-7-settings');
      await tester.close(app);
    }, skip: _out.isEmpty);
  }
}
