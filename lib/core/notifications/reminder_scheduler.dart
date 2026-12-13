import 'local_notifications.dart';

/// Reminder families, each owning an id range so one can be replaced without touching others.
enum ReminderKind {
  upasona(100000, 40),
  festival(200000, 16),
  study(300000, 7);

  const ReminderKind(this.base, this.maxPending);
  final int base;

  /// iOS keeps at most 64 pending notifications in total; these caps sum below that.
  final int maxPending;

  bool owns(int id) => id >= base && id < base + 100000;
}

/// Stable id for a reminder key (e.g. `2026-12-14:morning`) within its kind's range.
int reminderId(ReminderKind kind, String key) {
  var h = 0x811c9dc5;
  for (final c in key.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0x7fffffff;
  }
  return kind.base + h % 100000;
}

/// Replaces all pending reminders of a kind with a new plan (future ones only, nearest first).
class ReminderScheduler {
  ReminderScheduler(this.notifications, {DateTime Function()? now}) : _now = now ?? DateTime.now;
  final LocalNotifications notifications;
  final DateTime Function() _now;

  Future<int> replace(ReminderKind kind, List<ScheduledReminder> plan) async {
    final now = _now();
    final next = plan.where((r) => r.at.isAfter(now) && kind.owns(r.id)).toList()..sort((a, b) => a.at.compareTo(b.at));
    final keep = next.take(kind.maxPending).toList();
    final keepIds = {for (final r in keep) r.id};
    for (final id in await notifications.pendingIds()) {
      if (kind.owns(id) && !keepIds.contains(id)) await notifications.cancel(id);
    }
    for (final r in keep) {
      await notifications.schedule(r);
    }
    return keep.length;
  }

  Future<void> clear(ReminderKind kind) => replace(kind, const []);
}
