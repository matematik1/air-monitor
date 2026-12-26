import 'dart:io';

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:test/test.dart';

void main() {
  late Directory dir;
  late AppDatabase db;
  late DateTime now;
  late StoredProfile guest;
  late WatchRepository watches;
  late DeliveryRepository outbox;

  final criteria = SearchCriteria(
    origin: PlaceCode.airport('KRK'),
    destination: PlaceCode.airport('BCN'),
    tripType: TripType.oneWay,
    outbound: DateWindow(TravelDate(2027, 2, 10)),
    passengers: Passengers(adults: 1),
    market: MarketCode('UA'),
    displayCurrency: DisplayCurrency.eur,
  );

  Future<StoredWatch> newWatch(String profileId) async => ((await watches.create(
    profileId: profileId,
    criteria: criteria,
    rule: AlertRule(),
    today: TravelDate(2026, 12, 26),
  )) as WatchCreated).watch;

  AlertDecision decision(String watchId, {AlertKind kind = AlertKind.urgent, String key = 'k1'}) => AlertDecision(
    kind: kind,
    watchId: watchId,
    fare: ObservedFare(
      comparabilityKey: 'c',
      dates: DateCombination(TravelDate(2027, 2, 10)),
      total: Money.parse('50', Currency.eur),
      observedAt: now,
      dataKind: ProviderDataKind.live,
    ),
    idempotencyKey: key,
  );

  setUp(() async {
    now = DateTime.utc(2026, 12, 26, 10);
    dir = await Directory.systemTemp.createTemp('air_monitor_out_');
    db = await openEncryptedDatabase(File('${dir.path}${Platform.pathSeparator}t.db'), DatabaseKey.generate());
    guest = await ProfileRepository(
      db,
      clock: () => now,
    ).createGuest(locale: 'uk', displayCurrency: DisplayCurrency.eur, market: MarketCode('UA'));
    watches = WatchRepository(db, clock: () => now);
    outbox = DeliveryRepository(db, clock: () => now);
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<String> observation(String watchId) async =>
      (await db
              .into(db.priceObservations)
              .insertReturning(
                PriceObservationsCompanion.insert(
                  id: 'o-$watchId',
                  watchId: watchId,
                  profileId: guest.id,
                  providerId: 'aviasales',
                  dataKind: ProviderDataKind.live,
                  comparabilityKey: 'c',
                  outboundDate: '2027-02-10',
                  totalMinor: 5000,
                  currency: 'EUR',
                  passengerCount: 1,
                  completeness: PriceCompleteness.unknown,
                  nature: PriceNature.cachedObservation,
                  outboundStops: 0,
                  departureAt: now,
                  carriers: 'LO',
                  sellerName: 'Aviasales',
                  sellerUrl: 'https://www.aviasales.com/search/x',
                  observedAt: now,
                ),
              ))
          .id;

  test('enqueue is idempotent per alert and channel', () async {
    final w = await newWatch(guest.id);
    final o = await observation(w.id);
    const channels = {NotificationChannel.system, NotificationChannel.telegram};
    expect(
      await outbox.enqueue(profileId: guest.id, decision: decision(w.id), observationId: o, channels: channels),
      2,
    );
    expect(
      await outbox.enqueue(profileId: guest.id, decision: decision(w.id), observationId: o, channels: channels),
      0,
    );
    expect((await outbox.history(w.id)).alertsInLast24h, 1, reason: 'one alert, two channels');
  });

  test('failed deliveries back off and are finally abandoned', () async {
    final w = await newWatch(guest.id);
    final o = await observation(w.id);
    await outbox.enqueue(
      profileId: guest.id,
      decision: decision(w.id),
      observationId: o,
      channels: {NotificationChannel.system},
    );
    for (var attempt = 1; attempt <= DeliveryRepository.maxAttempts; attempt++) {
      final due = await outbox.due(channels: NotificationChannel.values.toSet());
      expect(due, hasLength(1), reason: 'attempt $attempt');
      await outbox.markFailed(due.single, 'offline');
      expect(await outbox.due(channels: NotificationChannel.values.toSet()), isEmpty);
      now = now.add(const Duration(hours: 3));
    }
    expect(await outbox.due(channels: NotificationChannel.values.toSet()), isEmpty);
  });

  test('alerts of a missing channel wait, but not longer than a day', () async {
    final w = await newWatch(guest.id);
    final o = await observation(w.id);
    const both = {NotificationChannel.system, NotificationChannel.telegram};
    await outbox.enqueue(profileId: guest.id, decision: decision(w.id), observationId: o, channels: both);
    expect(await outbox.due(channels: {NotificationChannel.system}), hasLength(1));
    expect(await outbox.due(channels: both), hasLength(2));
    now = now.add(const Duration(hours: 25));
    expect(await outbox.due(channels: both), isEmpty);
  });

  test('quiet hours postpone, also over midnight', () {
    const s = NotificationSettings(quietFromMinute: 22 * 60, quietToMinute: 7 * 60);
    expect(s.isQuietAt(DateTime(2026, 12, 26, 23)), isTrue);
    expect(s.isQuietAt(DateTime(2026, 12, 26, 6, 59)), isTrue);
    expect(s.isQuietAt(DateTime(2026, 12, 26, 7)), isFalse);
    expect(s.quietEnd(DateTime(2026, 12, 26, 23)), DateTime(2026, 12, 27, 7));
    expect(s.quietEnd(DateTime(2026, 12, 27, 1)), DateTime(2026, 12, 27, 7));
  });

  test('guest changes are never queued for the cloud, account changes are', () async {
    final queue = SyncQueueRepository(db, clock: () => now);
    await newWatch(guest.id);
    expect(await queue.pending(guest.id), isEmpty);

    final account = await ProfileRepository(db, clock: () => now).ensureAccount(authUserId: 'user-1', template: guest);
    final w = await newWatch(account.id);
    expect((await queue.pending(account.id)).single.operation, SyncOperation.upsert);

    final sent = (await queue.pending(account.id)).single;
    now = now.add(const Duration(seconds: 1));
    await watches.setStatus(profileId: account.id, watchId: w.id, status: WatchStatus.paused);
    await queue.acknowledge(sent);
    expect(await queue.pending(account.id), hasLength(1), reason: 'changed again while sending');

    await watches.delete(profileId: account.id, watchId: w.id);
    expect((await queue.pending(account.id)).single.operation, SyncOperation.delete);
  });

  test('watches expire after the last possible departure', () async {
    final w = await newWatch(guest.id);
    expect(await watches.expireOutdated(today: TravelDate(2027, 2, 10)), 0);
    expect(await watches.expireOutdated(today: TravelDate(2027, 2, 11)), 1);
    expect((await watches.find(profileId: guest.id, watchId: w.id))!.status, WatchStatus.expired);
  });

  test('exchange rates survive storage exactly', () async {
    final repo = ExchangeRateRepository(db);
    final snapshot = NbuRatesParser.parse([
      {'cc': 'EUR', 'rate': 47.9354, 'exchangedate': '26.12.2026'},
    ], fetchedAt: now);
    await repo.save(snapshot);
    await repo.save(snapshot);
    final back = (await repo.latest())!;
    expect(back.rateDate, TravelDate(2026, 12, 26));
    expect(back.uahPerUnit[Currency.eur], Rational.parse('47.9354'));
  });

  test('quota counter is kept per day', () async {
    final quota = DatabaseQuotaStore(db);
    expect(await quota.increment('aviasales', '2026-12-26'), 1);
    expect(await quota.increment('aviasales', '2026-12-26'), 2);
    expect(await quota.increment('aviasales', '2026-12-27'), 1);
    expect(await quota.used('aviasales', '2026-12-26'), 0);
  });
}
