import 'dart:io';

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:test/test.dart';

final today = TravelDate(2026, 12, 2);
var clockNow = DateTime.utc(2026, 12, 2, 10);
DateTime clock() => clockNow;

SearchCriteria criteria({String destination = 'WAW'}) => SearchCriteria(
  origin: PlaceCode.airport('KRK'),
  destination: PlaceCode.airport(destination),
  tripType: TripType.roundTrip,
  outbound: DateWindow(TravelDate(2026, 12, 20)),
  inbound: DateWindow(TravelDate(2026, 12, 27), flexDays: 1),
  passengers: Passengers(adults: 2, childAges: [7, 1]),
  market: MarketCode('UA'),
  displayCurrency: DisplayCurrency.eur,
);

ProviderQuery query(SearchCriteria c) => ProviderQuery(
  criteria: c,
  dates: DateCombination(TravelDate(2026, 12, 20), TravelDate(2026, 12, 27)),
  requestId: 'r1',
);

FareOffer offer({String total = '420.00', DateTime? observedAt}) {
  Leg leg(String from, String to, DateTime dep) => Leg([
    Segment(
      carrier: 'LO',
      flightNumber: '512',
      from: from,
      to: to,
      departure: ScheduledTime(utc: dep, utcOffsetMinutes: 60),
      arrival: ScheduledTime(utc: dep.add(const Duration(hours: 1)), utcOffsetMinutes: 60),
    ),
  ]);
  return FareOffer(
    providerId: 'liveprov',
    dataKind: ProviderDataKind.live,
    itinerary: Itinerary(
      outbound: leg('KRK', 'WAW', DateTime.utc(2026, 12, 20, 6)),
      inbound: leg('WAW', 'KRK', DateTime.utc(2026, 12, 27, 18)),
    ),
    price: FarePrice(total: Money.parse(total, Currency.eur), passengerCount: 4),
    conditions: const FareConditions(cabin: CabinClass.economy),
    seller: SellerLink.parse('https://www.example.com/book', sellerName: 'Example Air', allowedHosts: {'example.com'}),
    observedAt: observedAt ?? clockNow,
  );
}

void main() {
  late Directory dir;
  late AppDatabase db;
  late ProfileRepository profiles;
  late WatchRepository watches;
  late ObservationRepository observations;

  setUp(() async {
    clockNow = DateTime.utc(2026, 12, 2, 10);
    dir = await Directory.systemTemp.createTemp('air_monitor_repo_');
    db = AppDatabase(openEncryptedExecutor(File('${dir.path}${Platform.pathSeparator}t.db'), DatabaseKey.generate()));
    profiles = ProfileRepository(db, clock: clock);
    watches = WatchRepository(db, clock: clock);
    observations = ObservationRepository(db, clock: clock);
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<StoredProfile> guest() =>
      profiles.createGuest(locale: 'uk', displayCurrency: DisplayCurrency.eur, market: MarketCode('UA'));

  Future<StoredWatch> watchFor(StoredProfile p, {AlertRule? rule}) async {
    final result = await watches.create(
      profileId: p.id,
      criteria: criteria(),
      rule: rule ?? AlertRule(urgentMaxTotal: Money.parse('400', Currency.eur)),
      today: today,
    );
    return (result as WatchCreated).watch;
  }

  group('profiles', () {
    test('ensureGuest is idempotent', () async {
      final a = await profiles.ensureGuest(
        locale: 'en',
        displayCurrency: DisplayCurrency.uah,
        market: MarketCode('UA'),
      );
      final b = await profiles.ensureGuest(
        locale: 'en',
        displayCurrency: DisplayCurrency.uah,
        market: MarketCode('UA'),
      );
      expect(a.id, b.id);
      expect((await profiles.list()), hasLength(1));
    });
  });

  group('watches', () {
    test('round-trips criteria and rule', () async {
      final p = await guest();
      final w = await watchFor(p);
      expect(w.criteria.comparabilitySignature, criteria().comparabilitySignature);
      expect(w.criteria.passengers.childAges, [1, 7]);
      expect(w.criteria.inbound?.flexDays, 1);
      expect(w.rule.urgentMaxTotal, Money.parse('400', Currency.eur));
      expect(w.status, WatchStatus.active);
    });

    test('invalid criteria are rejected', () async {
      final p = await guest();
      final result = await watches.create(
        profileId: p.id,
        criteria: criteria(destination: 'KRK'),
        rule: AlertRule(),
        today: today,
      );
      expect((result as WatchCriteriaInvalid).issues, contains(CriteriaIssue.sameOriginAndDestination));
    });

    test('max 5 active watches; resume also respects it', () async {
      final p = await guest();
      for (var i = 0; i < 5; i++) {
        await watchFor(p);
      }
      final sixth = await watches.create(profileId: p.id, criteria: criteria(), rule: AlertRule(), today: today);
      expect((sixth as WatchRefused).reason, WatchCreateRefusal.activeLimitReached);

      final first = (await watches.listForProfile(p.id)).first;
      expect(await watches.setStatus(profileId: p.id, watchId: first.id, status: WatchStatus.paused), isTrue);
      await watchFor(p);
      expect(await watches.setStatus(profileId: p.id, watchId: first.id, status: WatchStatus.active), isFalse);
    });

    test('threshold must be in the display currency', () async {
      final p = await guest();
      final result = await watches.create(
        profileId: p.id,
        criteria: criteria(),
        rule: AlertRule(urgentMaxTotal: Money.parse('9000', Currency.uah)),
        today: today,
      );
      expect((result as WatchRefused).reason, WatchCreateRefusal.thresholdCurrencyMismatch);
    });

    test('another profile cannot read, change or delete the watch', () async {
      final owner = await guest();
      final other = await guest();
      final w = await watchFor(owner);
      expect(await watches.find(profileId: other.id, watchId: w.id), isNull);
      expect(await watches.setStatus(profileId: other.id, watchId: w.id, status: WatchStatus.paused), isFalse);
      expect(await watches.delete(profileId: other.id, watchId: w.id), isFalse);
      expect(await watches.listForProfile(other.id), isEmpty);
      expect(await watches.find(profileId: owner.id, watchId: w.id), isNotNull);
    });

    test('failed check never updates last success', () async {
      final p = await guest();
      final w = await watchFor(p);
      await watches.recordCheck(profileId: p.id, watchId: w.id, checkedAt: clockNow);
      final later = clockNow.add(const Duration(days: 1));
      await watches.recordCheck(profileId: p.id, watchId: w.id, checkedAt: later, errorCode: 'timeout');
      final stored = (await watches.find(profileId: p.id, watchId: w.id))!;
      expect(stored.lastSuccessAt, clockNow);
      expect(stored.lastCheckedAt, later);
      expect(stored.lastErrorCode, 'timeout');
    });
  });

  group('observations', () {
    test('records and finds the last comparable price', () async {
      final p = await guest();
      final w = await watchFor(p);
      final q = query(w.criteria);
      final first = offer(total: '420.00', observedAt: clockNow.subtract(const Duration(days: 1)));
      await observations.record(profileId: p.id, watchId: w.id, query: q, offer: first);
      final key = ComparabilityKey.of(q, first);

      final previous = await observations.lastComparableTotal(
        profileId: p.id,
        watchId: w.id,
        comparabilityKey: key,
        before: clockNow,
      );
      expect(previous, Money.parse('420.00', Currency.eur));

      final history = await observations.history(profileId: p.id, watchId: w.id);
      expect(history.single.sellerUrl.host, 'www.example.com');
      expect(history.single.carriers, ['LO']);
    });

    test('the same cached finding is stored once', () async {
      final p = await guest();
      final w = await watchFor(p);
      final a = await observations.record(profileId: p.id, watchId: w.id, query: query(w.criteria), offer: offer());
      final b = await observations.record(profileId: p.id, watchId: w.id, query: query(w.criteria), offer: offer());
      expect(b, a);
      expect(await observations.history(profileId: p.id, watchId: w.id), hasLength(1));
    });

    test('refuses demo offers and foreign watches', () async {
      final p = await guest();
      final other = await guest();
      final w = await watchFor(p);
      expect(
        await observations.record(profileId: other.id, watchId: w.id, query: query(w.criteria), offer: offer()),
        isNull,
      );

      final demo = FakeOfferFactory.demo();
      expect(
        () => observations.record(profileId: p.id, watchId: w.id, query: query(w.criteria), offer: demo),
        throwsArgumentError,
      );
    });

    test('pins are limited to 3 per profile', () async {
      final p = await guest();
      final w = await watchFor(p);
      final ids = <String>[];
      for (var i = 0; i < 4; i++) {
        ids.add(
          (await observations.record(
            profileId: p.id,
            watchId: w.id,
            query: query(w.criteria),
            offer: offer(observedAt: clockNow.subtract(Duration(hours: i))),
          ))!,
        );
      }
      for (var i = 0; i < 3; i++) {
        expect(await observations.pin(profileId: p.id, observationId: ids[i]), PinOutcome.pinned);
      }
      expect(await observations.pin(profileId: p.id, observationId: ids[3]), PinOutcome.limitReached);
      expect(await observations.pin(profileId: p.id, observationId: ids[0]), PinOutcome.alreadyPinned);
    });

    test('retention deletes expired unpinned history after 15 days', () async {
      final p = await guest();
      final w = await watchFor(p);
      final q = query(w.criteria);
      final old = (await observations.record(
        profileId: p.id,
        watchId: w.id,
        query: q,
        offer: offer(observedAt: clockNow.subtract(const Duration(days: 16))),
      ))!;
      final oldPinned = (await observations.record(
        profileId: p.id,
        watchId: w.id,
        query: q,
        offer: offer(observedAt: clockNow.subtract(const Duration(days: 20))),
      ))!;
      final fresh = (await observations.record(profileId: p.id, watchId: w.id, query: q, offer: offer()))!;
      await observations.pin(profileId: p.id, observationId: oldPinned);

      final plan = await observations.applyRetention();
      expect(plan.deleteIds, {old});
      final remaining = (await observations.history(profileId: p.id, watchId: w.id)).map((o) => o.id).toSet();
      expect(remaining, {oldPinned, fresh});
    });

    test('deleting a watch removes its history', () async {
      final p = await guest();
      final w = await watchFor(p);
      await observations.record(profileId: p.id, watchId: w.id, query: query(w.criteria), offer: offer());
      expect(await watches.delete(profileId: p.id, watchId: w.id), isTrue);
      expect(await observations.history(profileId: p.id, watchId: w.id), isEmpty);
    });
  });
}

abstract final class FakeOfferFactory {
  static FareOffer demo() {
    final live = offer();
    return FareOffer(
      providerId: live.providerId,
      dataKind: ProviderDataKind.demo,
      itinerary: live.itinerary,
      price: live.price,
      conditions: live.conditions,
      seller: live.seller,
      observedAt: live.observedAt,
    );
  }
}
