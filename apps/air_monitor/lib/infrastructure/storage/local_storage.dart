import 'dart:io';

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:path_provider/path_provider.dart';

import 'secure_key_store.dart';

/// Outcome of opening local storage at startup; the UI shows it honestly.
sealed class LocalStorageState {
  const LocalStorageState();
}

final class StorageReady extends LocalStorageState {
  const StorageReady({required this.database, required this.activeProfile});

  final AppDatabase database;
  final StoredProfile activeProfile;
}

enum StorageProblem {
  /// Database exists but its key is gone; data cannot be decrypted.
  keyMissing,

  /// The file cannot be decrypted with the key.
  cannotOpen,

  /// Secure storage, the file system or the encryption library failed.
  unavailable,
}

final class StorageUnavailable extends LocalStorageState {
  const StorageUnavailable(this.problem);

  final StorageProblem problem;
}

const String databaseFileName = 'air_monitor.db';

/// Opens the encrypted database and picks the active profile, creating a
/// guest on first run. Never deletes or recreates data on failure.
Future<LocalStorageState> openLocalStorage({
  required String locale,
  DatabaseKeyStore? keyStore,
  Directory? directory,
}) async {
  AppDatabase? database;
  try {
    final dir = directory ?? await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    final file = File('${dir.path}${Platform.pathSeparator}$databaseFileName');
    final key = await obtainDatabaseKey(keyStore ?? databaseKeyStore(), databaseExists: await file.exists());
    database = await openEncryptedDatabase(file, key);
    final profiles = ProfileRepository(database);
    final chosen = await DeviceStateRepository(database).read(DeviceStateRepository.activeProfile);
    // Many Ukrainians run Windows or Android in Russian.
    final uk = locale == 'uk' || locale == 'ru';
    final profile =
        (chosen == null ? null : await profiles.find(chosen)) ??
        await profiles.ensureGuest(
          locale: uk ? 'uk' : 'en',
          displayCurrency: uk ? DisplayCurrency.uah : DisplayCurrency.eur,
          market: MarketCode('UA'),
        );
    return StorageReady(database: database, activeProfile: profile);
  } on DatabaseKeyMissing {
    return const StorageUnavailable(StorageProblem.keyMissing);
  } on DatabaseOpenFailure catch (e) {
    await database?.close();
    // Without the encryption library the data itself is fine: starting over
    // must not even be offered.
    return StorageUnavailable(switch (e.problem) {
      DatabaseOpenProblem.encryptionUnavailable => StorageProblem.unavailable,
      DatabaseOpenProblem.wrongKeyOrCorrupt => StorageProblem.cannotOpen,
    });
  } on Object {
    // Details deliberately not surfaced (may contain paths).
    await database?.close();
    return const StorageUnavailable(StorageProblem.unavailable);
  }
}

/// Moves an unreadable database aside so the app can start empty. Called
/// only after the user confirmed; the old files and their key stay.
Future<void> setAsideUnreadableStorage({Directory? directory, DatabaseKeyStore? keyStore, DateTime? now}) async {
  final dir = directory ?? await getApplicationSupportDirectory();
  final stamp = (now ?? DateTime.now()).toUtc().toIso8601String().replaceAll(RegExp('[:.]'), '-');
  for (final suffix in ['', '-wal', '-shm']) {
    final file = File('${dir.path}${Platform.pathSeparator}$databaseFileName$suffix');
    if (await file.exists()) await file.rename('${file.path}.unreadable-$stamp');
  }
  await (keyStore ?? databaseKeyStore()).setAside('unreadable-$stamp');
}
