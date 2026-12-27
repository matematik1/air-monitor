import 'dart:io';

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:test/test.dart';

void main() {
  test('a database of the first version keeps its watches and gains flights', () async {
    final dir = await Directory.systemTemp.createTemp('air_monitor_mig_');
    final file = File('${dir.path}${Platform.pathSeparator}t.db');
    final key = DatabaseKey.generate();
    final criteria = SearchCriteria(
      origin: PlaceCode.airport('KRK'),
      destination: PlaceCode.airport('BCN'),
      tripType: TripType.oneWay,
      outbound: DateWindow(TravelDate(2027, 2, 10)),
      passengers: Passengers(adults: 2),
      market: MarketCode('UA'),
      displayCurrency: DisplayCurrency.uah,
    );
    Future<CreateWatchResult> add(AppDatabase db, String profileId, [FlightChoice? flight]) =>
        WatchRepository(db, clock: () => DateTime.utc(2027)).create(
          profileId: profileId,
          criteria: criteria,
          rule: AlertRule(),
          today: TravelDate(2027, 1, 1),
          flight: flight,
        );

    // Turn a fresh database back into version 1.
    var db = AppDatabase(openEncryptedExecutor(file, key));
    final profile = await ProfileRepository(
      db,
    ).createGuest(locale: 'uk', displayCurrency: DisplayCurrency.uah, market: MarketCode('UA'));
    await add(db, profile.id);
    await db.customStatement('ALTER TABLE watches DROP COLUMN flight');
    await db.customStatement('PRAGMA user_version = 1');
    await db.close();

    db = AppDatabase(openEncryptedExecutor(file, key));
    final old = (await WatchRepository(db).listForProfile(profile.id)).single;
    expect((old.criteria.passengers.adults, old.flight), (2, null));
    final added = await add(db, profile.id, FlightChoice(['W62003']));
    expect((added as WatchCreated).watch.flight?.code, 'W62003');
    await db.close();
    await dir.delete(recursive: true);
  });

  test('the followed flight travels to other devices', () async {
    final dir = await Directory.systemTemp.createTemp('air_monitor_mig_');
    final db = AppDatabase(
      openEncryptedExecutor(File('${dir.path}${Platform.pathSeparator}t.db'), DatabaseKey.generate()),
    );
    final profiles = ProfileRepository(db);
    final profile = await profiles.createGuest(
      locale: 'uk',
      displayCurrency: DisplayCurrency.uah,
      market: MarketCode('UA'),
    );
    final created = await WatchRepository(db, clock: () => DateTime.utc(2027)).create(
      profileId: profile.id,
      criteria: SearchCriteria(
        origin: PlaceCode.airport('KRK'),
        destination: PlaceCode.airport('BCN'),
        tripType: TripType.oneWay,
        outbound: DateWindow(TravelDate(2027, 2, 10)),
        passengers: Passengers(adults: 1),
        market: MarketCode('UA'),
        displayCurrency: DisplayCurrency.uah,
      ),
      rule: AlertRule(),
      today: TravelDate(2027, 1, 1),
      flight: FlightChoice(['FR2204']),
    );
    final id = (created as WatchCreated).watch.id;
    final sync = SyncRepository(db, clock: () => DateTime.utc(2027));
    final record = (await sync.watch(profile.id, id))!;
    await sync.deleteWatch(profile.id, id);
    expect(await sync.applyWatch(profile.id, record), isTrue);
    // A record of a device that does not know flights yet still applies.
    final watch = Map.of(record.data['watch'] as Map<String, dynamic>)..remove('flight');
    final older = SyncRecord(
      id: id,
      data: {...record.data, 'watch': watch},
      updatedAt: record.updatedAt.add(const Duration(minutes: 1)),
    );
    expect((await WatchRepository(db).find(profileId: profile.id, watchId: id))!.flight?.code, 'FR2204');
    expect(await sync.applyWatch(profile.id, older), isTrue);
    await db.close();
    await dir.delete(recursive: true);
  });
}
