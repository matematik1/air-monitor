import 'dart:convert';
import 'dart:io';

import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:test/test.dart';

final class MemoryKeyStore implements DatabaseKeyStore {
  DatabaseKey? stored;

  @override
  Future<DatabaseKey?> read() async => stored;

  @override
  Future<void> write(DatabaseKey key) async => stored = key;

  @override
  Future<void> delete() async => stored = null;
}

void main() {
  late Directory dir;
  late File file;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('air_monitor_enc_');
    file = File('${dir.path}${Platform.pathSeparator}test.db');
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  Future<void> writeSecret(DatabaseKey key) async {
    final db = AppDatabase(openEncryptedExecutor(file, key));
    await db.into(db.airports).insert(AirportsCompanion.insert(
          iata: 'KBP',
          countryCode: 'UA',
          nameEn: 'SECRET-MARKER Boryspil',
          cityEn: 'Kyiv',
        ));
    await db.close();
  }

  test('file on disk is encrypted', () async {
    final key = DatabaseKey.generate();
    await writeSecret(key);

    final bytes = await file.readAsBytes();
    final asText = latin1.decode(bytes);
    expect(asText.startsWith('SQLite format 3'), isFalse);
    expect(asText.contains('SECRET-MARKER'), isFalse);
  });

  test('same key reads data back', () async {
    final key = DatabaseKey.generate();
    await writeSecret(key);

    final db = AppDatabase(openEncryptedExecutor(file, key));
    final rows = await db.select(db.airports).get();
    expect(rows.single.nameEn, 'SECRET-MARKER Boryspil');
    await db.close();
  });

  test('wrong key fails closed', () async {
    await writeSecret(DatabaseKey.generate());

    await expectLater(
      openEncryptedDatabase(file, DatabaseKey.generate()),
      throwsA(isA<DatabaseOpenFailure>().having((e) => e.problem, 'problem', DatabaseOpenProblem.wrongKeyOrCorrupt)),
    );
  });

  test('SQLite3MultipleCiphers is linked', () {
    expect(ensureEncryptionAvailable, returnsNormally);
  });

  test('openEncryptedDatabase opens with the right key', () async {
    final key = DatabaseKey.generate();
    await writeSecret(key);
    final db = await openEncryptedDatabase(file, key);
    expect(await db.select(db.airports).get(), hasLength(1));
    await db.close();
  });

  test('key store: new key for new database, refuse when key is lost', () async {
    final store = MemoryKeyStore();
    final key = await obtainDatabaseKey(store, databaseExists: false);
    expect(await obtainDatabaseKey(store, databaseExists: true), key);

    await store.delete();
    expect(
      () => obtainDatabaseKey(store, databaseExists: true),
      throwsA(isA<DatabaseKeyMissing>()),
    );
  });

  test('key is redacted in toString and validated', () {
    final key = DatabaseKey.generate();
    expect(key.toString(), isNot(contains(key.hex)));
    expect(() => DatabaseKey.fromHex("abc'; DROP TABLE x; --"), throwsFormatException);
  });

  test('foreign keys are enforced', () async {
    final db = AppDatabase(openEncryptedExecutor(file, DatabaseKey.generate()));
    final now = DateTime.utc(2026, 12, 2);
    await expectLater(
      db.into(db.alertRules).insert(AlertRulesCompanion.insert(watchId: 'missing', updatedAt: now)),
      throwsA(anything),
    );
    await db.close();
  });
}
