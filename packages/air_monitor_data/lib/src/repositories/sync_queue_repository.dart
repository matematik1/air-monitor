import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/enums.dart';

final class PendingChange {
  const PendingChange(this.entity, this.entityId, this.operation, this.changedAt);

  final SyncEntity entity;
  final String entityId;
  final SyncOperation operation;
  final DateTime changedAt;
}

/// Offline queue of the cloud mirror (PLAN 2.4). Only account profiles are
/// queued: guest data never leaves the device.
final class SyncQueueRepository {
  SyncQueueRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  Future<void> changed(SyncEntity entity, String entityId, String profileId) =>
      _put(entity, entityId, profileId, SyncOperation.upsert);

  Future<void> deleted(SyncEntity entity, String entityId, String profileId) =>
      _put(entity, entityId, profileId, SyncOperation.delete);

  Future<void> _put(SyncEntity entity, String entityId, String profileId, SyncOperation operation) async {
    final profile = await (_db.select(_db.profiles)..where((p) => p.id.equals(profileId))).getSingleOrNull();
    if (profile == null || profile.kind != ProfileKind.account) return;
    await _db
        .into(_db.syncQueue)
        .insertOnConflictUpdate(
          SyncQueueCompanion.insert(
            entity: entity,
            entityId: entityId,
            profileId: profileId,
            operation: operation,
            changedAt: _clock().toUtc(),
          ),
        );
  }

  Future<List<PendingChange>> pending(String profileId, {int limit = 200}) async {
    final rows =
        await (_db.select(_db.syncQueue)
              ..where((q) => q.profileId.equals(profileId))
              ..orderBy([(q) => OrderingTerm.asc(q.changedAt)])
              ..limit(limit))
            .get();
    return [for (final r in rows) PendingChange(r.entity, r.entityId, r.operation, r.changedAt.toUtc())];
  }

  /// Removes a sent change unless the entity changed again meanwhile.
  Future<void> acknowledge(PendingChange change) =>
      (_db.delete(_db.syncQueue)..where(
            (q) =>
                q.entity.equalsValue(change.entity) &
                q.entityId.equals(change.entityId) &
                q.changedAt.equals(change.changedAt),
          ))
          .go();
}
