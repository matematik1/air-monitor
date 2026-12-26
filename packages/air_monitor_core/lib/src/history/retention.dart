/// Minimal view of a stored observation for retention decisions.
final class RetainedObservation {
  RetainedObservation({
    required this.id,
    required this.profileId,
    required DateTime observedAt,
    DateTime? pinnedAt,
  })  : observedAt = observedAt.toUtc(),
        pinnedAt = pinnedAt?.toUtc();

  final String id;
  final String profileId;
  final DateTime observedAt;

  /// When the user pinned it; `null` if not pinned.
  final DateTime? pinnedAt;

  bool get isPinned => pinnedAt != null;
}

enum PinRefusal { limitReached, alreadyPinned }

/// What a retention pass should change.
final class RetentionPlan {
  const RetentionPlan({required this.deleteIds, required this.unpinIds});

  /// Expired, unpinned observations to delete (locally and in sync).
  final Set<String> deleteIds;

  /// Pins over the per-profile limit after a sync merge; the oldest pins are
  /// released first. They become ordinary records and expire normally.
  final Set<String> unpinIds;

  bool get isEmpty => deleteIds.isEmpty && unpinIds.isEmpty;
}

/// History retention (PLAN 2.9, ARCHITECTURE §8): observations older than
/// [retention] are removed unless pinned; at most [maxPinsPerProfile] pins.
final class RetentionPolicy {
  const RetentionPolicy({
    this.retention = const Duration(days: 15),
    this.maxPinsPerProfile = 3,
  });

  final Duration retention;
  final int maxPinsPerProfile;

  /// Checks whether [candidate] may be pinned given the profile's records.
  PinRefusal? checkPin(RetainedObservation candidate, Iterable<RetainedObservation> profileRecords) {
    if (candidate.isPinned) return PinRefusal.alreadyPinned;
    final pinned = profileRecords
        .where((r) => r.profileId == candidate.profileId && r.isPinned && r.id != candidate.id)
        .length;
    return pinned >= maxPinsPerProfile ? PinRefusal.limitReached : null;
  }

  /// Computes deletions and over-limit unpins for all given records.
  ///
  /// Over-limit pins are resolved first, so a released pin that is already
  /// expired is deleted in the same pass. Ties on `pinnedAt` break by id to
  /// keep every device's result identical.
  RetentionPlan plan(Iterable<RetainedObservation> records, {required DateTime now}) {
    final cutoff = now.toUtc().subtract(retention);
    final byProfile = <String, List<RetainedObservation>>{};
    for (final record in records) {
      if (record.isPinned) (byProfile[record.profileId] ??= []).add(record);
    }

    final unpin = <String>{};
    for (final pins in byProfile.values) {
      if (pins.length <= maxPinsPerProfile) continue;
      pins.sort((a, b) {
        final byTime = b.pinnedAt!.compareTo(a.pinnedAt!); // newest first
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });
      unpin.addAll(pins.skip(maxPinsPerProfile).map((r) => r.id));
    }

    final delete = <String>{
      for (final record in records)
        if ((!record.isPinned || unpin.contains(record.id)) && record.observedAt.isBefore(cutoff)) record.id,
    };
    return RetentionPlan(deleteIds: delete, unpinIds: unpin.difference(delete));
  }
}
