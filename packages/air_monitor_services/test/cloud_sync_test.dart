import 'dart:io';

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
import 'package:test/test.dart';

/// Cloud in memory, last writer wins, like the database functions.
final class MemoryCloud implements CloudGateway {
  final Map<String, (SyncRecord, bool, int)> watches = {};
  final Set<String> refuse = {};
  final Set<String> released = {};
  int _time = 0;

  @override
  Future<void> push(SyncEntity entity, SyncRecord record) async {
    if (refuse.contains(record.id)) throw const CloudRejected('54000');
    if (entity != SyncEntity.watch) return;
    final known = watches[record.id];
    if (known != null && !record.updatedAt.isAfter(known.$1.updatedAt)) return;
    watches[record.id] = (record, false, ++_time);
  }

  @override
  Future<void> pushDeletion(SyncEntity entity, String id, DateTime changedAt) async {
    if (entity == SyncEntity.observation) released.add(id);
    final known = watches[id];
    if (known == null || !changedAt.isAfter(known.$1.updatedAt)) return;
    watches[id] = (SyncRecord(id: id, data: const {}, updatedAt: changedAt), true, ++_time);
  }

  @override
  Future<List<CloudChange>> pull(SyncEntity entity, String? cursor) async => entity != SyncEntity.watch
      ? []
      : [
          for (final (record, deleted, time) in watches.values)
            if (time > int.parse(cursor ?? '0'))
              CloudChange(entity: entity, record: record, deleted: deleted, cursor: '$time'),
        ];
}

final class Device {
  Device(this.db, this.profile, this.clock);

  final AppDatabase db;
  final StoredProfile profile;
  final DateTime Function() clock;

  WatchRepository get watches => WatchRepository(db, clock: clock);

  Future<void> sync(CloudGateway cloud) => CloudSync(
    queue: SyncQueueRepository(db, clock: clock),
    records: SyncRepository(db, clock: clock),
    device: DeviceStateRepository(db),
    gateway: cloud,
  ).run(profile.id);

  Future<StoredWatch> add() async => (await watches.create(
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
  ) as WatchCreated).watch;
}

void main() {
  late Directory dir;
  late DateTime now;
  late MemoryCloud cloud;
  late Device pc;
  late Device phone;

  Future<Device> device(String name) async {
    final db = await openEncryptedDatabase(
      File('${dir.path}${Platform.pathSeparator}$name.db'),
      DatabaseKey.generate(),
    );
    final profiles = ProfileRepository(db);
    final guest = await profiles.createGuest(
      locale: 'uk',
      displayCurrency: DisplayCurrency.uah,
      market: MarketCode('UA'),
    );
    return Device(db, await profiles.ensureAccount(authUserId: 'user', template: guest), () => now);
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('air_monitor_sync_');
    now = DateTime.utc(2027, 1, 1, 12);
    cloud = MemoryCloud();
    pc = await device('pc');
    phone = await device('phone');
  });

  tearDown(() async {
    await pc.db.close();
    await phone.db.close();
    await dir.delete(recursive: true);
  });

  test('a price check on the phone does not undo an edit on the PC', () async {
    final id = (await pc.add()).id;
    await pc.sync(cloud);
    await phone.sync(cloud);
    now = now.add(const Duration(minutes: 1));
    await pc.watches.setStatus(profileId: pc.profile.id, watchId: id, status: WatchStatus.paused);
    await pc.sync(cloud);
    now = now.add(const Duration(hours: 1));
    await phone.watches.recordCheck(profileId: phone.profile.id, watchId: id, checkedAt: now);
    await phone.sync(cloud);
    final watch = (await phone.watches.find(profileId: phone.profile.id, watchId: id))!;
    expect((watch.status, watch.lastSuccessAt), (WatchStatus.paused, now));
  });

  test('a refused record does not hold up the others or the pull', () async {
    final refused = await pc.add();
    now = now.add(const Duration(seconds: 1));
    final fine = await pc.add();
    final other = await phone.add();
    await phone.sync(cloud);
    cloud.refuse.add(refused.id);
    await expectLater(pc.sync(cloud), throwsA(isA<CloudUnavailable>()));
    expect(cloud.watches.keys, contains(fine.id));
    expect(await pc.watches.find(profileId: pc.profile.id, watchId: other.id), isNotNull);
    cloud.refuse.clear();
    await pc.sync(cloud);
    expect(cloud.watches.keys, contains(refused.id));
  });

  test('a record this version cannot read is skipped', () async {
    final good = await pc.add();
    await pc.sync(cloud);
    final record = cloud.watches[good.id]!.$1;
    const broken = '00000000-0000-4000-8000-00000000000b';
    final watch = {...record.data['watch'] as Map<String, dynamic>, 'displayCurrency': 'GBP'};
    cloud.watches[broken] = (
      SyncRecord(id: broken, data: {...record.data, 'watch': watch}, updatedAt: record.updatedAt),
      false,
      9,
    );
    await phone.sync(cloud);
    expect((await phone.watches.listForProfile(phone.profile.id)).map((w) => w.id), [good.id]);
  });

  test('a slow clock loses nothing that others changed', () async {
    final first = await pc.add();
    now = now.add(const Duration(minutes: 5));
    final second = await pc.add();
    await pc.sync(cloud);
    now = now.subtract(const Duration(hours: 5));
    await phone.sync(cloud);
    expect((await phone.watches.listForProfile(phone.profile.id)).map((w) => w.id).toSet(), {first.id, second.id});
  });

  test('a change made with a clock ahead is sent as made now', () async {
    final right = now;
    now = now.add(const Duration(days: 30));
    final id = (await pc.add()).id;
    now = right;
    await pc.sync(cloud);
    expect(cloud.watches[id]!.$1.updatedAt, right);
  });

  test('edits and deletions made with a slow clock still count', () async {
    final first = await pc.add();
    final second = await pc.add();
    await pc.sync(cloud);
    now = now.subtract(const Duration(hours: 5));
    await phone.sync(cloud);
    await phone.watches.setStatus(profileId: phone.profile.id, watchId: first.id, status: WatchStatus.paused);
    await phone.watches.delete(profileId: phone.profile.id, watchId: second.id);
    await phone.sync(cloud);
    now = now.add(const Duration(hours: 6));
    await pc.sync(cloud);
    final left = await pc.watches.listForProfile(pc.profile.id);
    expect([for (final w in left) (w.id, w.status)], [(first.id, WatchStatus.paused)]);
  });

  test('a deletion made with a clock ahead is sent as made now', () async {
    final id = (await pc.add()).id;
    await pc.sync(cloud);
    final right = now.add(const Duration(minutes: 1));
    now = now.add(const Duration(days: 30));
    await pc.watches.delete(profileId: pc.profile.id, watchId: id);
    now = right;
    await pc.sync(cloud);
    expect((cloud.watches[id]!.$1.updatedAt, cloud.watches[id]!.$2), (right, true));
  });

  test('expiry under a wrong clock does not undo a deletion elsewhere', () async {
    final id = (await pc.add()).id;
    await pc.sync(cloud);
    await phone.sync(cloud);
    await pc.watches.expireOutdated(today: TravelDate(2028, 1, 1));
    now = now.add(const Duration(minutes: 1));
    await phone.watches.delete(profileId: phone.profile.id, watchId: id);
    await phone.sync(cloud);
    now = now.add(const Duration(minutes: 1));
    await pc.sync(cloud);
    expect(await pc.watches.listForProfile(pc.profile.id), isEmpty);
  });

  test('releasing the pin of an expired price reaches the cloud', () async {
    final watch = await pc.add();
    final prices = ObservationRepository(pc.db, clock: () => now);
    const id = '00000000-0000-4000-8000-0000000000aa';
    await pc.db.customStatement(
      'INSERT INTO price_observations (id, watch_id, profile_id, provider_id, data_kind, comparability_key, '
      'outbound_date, total_minor, currency, passenger_count, completeness, nature, outbound_stops, departure_at, '
      "carriers, seller_name, seller_url, observed_at, pinned_at) SELECT ?, id, profile_id, 'google', 'live', 'k', "
      "outbound_date, 100, 'EUR', 1, 'complete', 'liveQuote', 0, ?, 'FR', 'x', 'https://x.example', ?, ? FROM watches WHERE id = ?",
      [
        id,
        '2027-02-10T10:00:00.000Z',
        now.subtract(const Duration(days: 20)).toIso8601String(),
        now.toIso8601String(),
        watch.id,
      ],
    );
    expect(await prices.unpin(profileId: pc.profile.id, observationId: id), isTrue);
    expect((await prices.applyRetention()).deleteIds, [id]);
    await pc.sync(cloud);
    expect(cloud.released, {id});
  });

  test('a tampered record cannot freeze the app', () async {
    final good = await pc.add();
    await pc.sync(cloud);
    final record = cloud.watches[good.id]!.$1;
    final base = record.data['watch'] as Map<String, dynamic>;
    void plant(String id, Map<String, dynamic> watch, DateTime at) =>
        cloud.watches[id] = (SyncRecord(id: id, data: {...record.data, 'watch': watch}, updatedAt: at), false, 9);
    plant('00000000-0000-4000-8000-00000000000c', {...base, 'outboundFlexDays': 9000}, record.updatedAt);
    plant('00000000-0000-4000-8000-00000000000d', {...base, 'adults': 400}, record.updatedAt);
    await phone.sync(cloud);
    expect((await phone.watches.listForProfile(phone.profile.id)).map((w) => w.id), [good.id]);
  });

  test('an edit made with a clock ahead gives way to a later honest one', () async {
    final id = (await pc.add()).id;
    await pc.sync(cloud);
    await phone.sync(cloud);
    final right = now;
    now = now.add(const Duration(days: 60));
    await phone.watches.setStatus(profileId: phone.profile.id, watchId: id, status: WatchStatus.paused);
    now = right.add(const Duration(minutes: 5));
    await pc.watches.setStatus(profileId: pc.profile.id, watchId: id, status: WatchStatus.active);
    await pc.sync(cloud);
    final change = cloud.watches[id]!.$1;
    expect(await SyncRepository(phone.db, clock: () => now).applyWatch(phone.profile.id, change), isTrue);
  });

  test('synced times are stored in UTC like local ones', () async {
    await pc.add();
    await pc.sync(cloud);
    await phone.sync(cloud);
    final rows = await phone.db.customSelect('SELECT updated_at, created_at FROM watches').get();
    expect(rows.single.data.values, everyElement(endsWith('Z')));
  });
}
