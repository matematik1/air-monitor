import 'package:air_monitor_data/air_monitor_data.dart';

/// One change from the cloud mirror.
final class CloudChange {
  const CloudChange({required this.entity, required this.record, required this.deleted, required this.cursor});

  final SyncEntity entity;
  final SyncRecord record;
  final bool deleted;

  /// Server time of the change; only ever compared with itself.
  final String cursor;
}

final class CloudUnavailable implements Exception {
  const CloudUnavailable([this.code = 'cloud_unavailable']);

  final String code;
}

/// The cloud refused this one record; others may still go through.
final class CloudRejected implements Exception {
  const CloudRejected(this.code);

  final String code;
}

/// The signed-in user's rows; the server enforces ownership (RLS).
abstract interface class CloudGateway {
  Future<void> push(SyncEntity entity, SyncRecord record);
  /// Of a price only its pin is released; the rest expires by itself.
  Future<void> pushDeletion(SyncEntity entity, String id, DateTime changedAt);

  /// Changes after [cursor], oldest first, at most one page.
  Future<List<CloudChange>> pull(SyncEntity entity, String? cursor);
}

/// Two-way sync of one account profile (PLAN 2.4): sends the offline queue,
/// then applies what other devices changed. Last writer wins per watch.
final class CloudSync {
  CloudSync({required this.queue, required this.records, required this.device, required this.gateway});

  final SyncQueueRepository queue;
  final SyncRepository records;
  final DeviceStateRepository device;
  final CloudGateway gateway;

  static const _order = [SyncEntity.watch, SyncEntity.observation, SyncEntity.preferences];

  /// Throws [CloudUnavailable]; whatever was already sent stays sent. A
  /// refused record stays queued and never holds up the others or the pull.
  Future<void> run(String profileId) async {
    final refused = await _push(profileId);
    for (final entity in _order) {
      await _pull(profileId, entity);
    }
    if (refused) throw const CloudUnavailable('changes_refused');
  }

  /// Returns true when the cloud refused something.
  Future<bool> _push(String profileId) async {
    final kept = <(SyncEntity, String)>{};
    final refusedWatches = <String>{};
    while (true) {
      final pending = (await queue.pending(
        profileId,
        limit: 200 + kept.length,
      )).where((c) => !kept.contains((c.entity, c.entityId))).toList();
      if (pending.isEmpty) return kept.isNotEmpty;
      pending.sort((a, b) => _order.indexOf(a.entity).compareTo(_order.indexOf(b.entity)));
      for (final change in pending) {
        try {
          if (change.operation == SyncOperation.delete) {
            await gateway.pushDeletion(change.entity, change.entityId, await records.sendable(change.changedAt));
          } else {
            final record = switch (change.entity) {
              SyncEntity.watch => await records.watch(profileId, change.entityId),
              SyncEntity.observation => await records.observation(profileId, change.entityId),
              SyncEntity.preferences => await records.preferences(profileId),
            };
            // The cloud ignores prices of a watch it does not know.
            if (change.entity == SyncEntity.observation && refusedWatches.contains(record?.parentId)) {
              kept.add((change.entity, change.entityId));
              continue;
            }
            // Gone locally (deleted watch, expired history): nothing to send.
            if (record != null) await gateway.push(change.entity, record);
          }
        } on CloudRejected {
          kept.add((change.entity, change.entityId));
          if (change.entity == SyncEntity.watch) refusedWatches.add(change.entityId);
          continue;
        }
        await queue.acknowledge(change);
      }
    }
  }

  Future<void> _pull(String profileId, SyncEntity entity) async {
    final key = '${DeviceStateRepository.cloudCursor}:${entity.name}:${profileId.substring(0, 8)}';
    var cursor = await device.read(key);
    while (true) {
      final page = await gateway.pull(entity, cursor);
      if (page.isEmpty) return;
      for (final change in page) {
        switch (entity) {
          case SyncEntity.watch:
            if (change.deleted) {
              await records.deleteWatch(profileId, change.record.id);
            } else {
              await records.applyWatch(profileId, change.record);
            }
          case SyncEntity.observation:
            await records.applyObservation(profileId, change.record);
          case SyncEntity.preferences:
            await records.applyPreferences(profileId, change.record);
        }
      }
      final next = page.last.cursor;
      if (next == cursor) return;
      cursor = next;
      await device.write(key, cursor);
    }
  }
}
