import '../../../core/recurrence/next_occurrence.dart';
import '../../../core/recurrence/wall_clock.dart';
import '../../../core/reminders/reminder.dart';

/// Một lịch kèm mốc cần hiện trên màn.
class ReminderEntry {
  const ReminderEntry({
    required this.reminder,
    required this.at,
    required this.wall,
    this.missed = false,
  });

  final Reminder reminder;

  /// Lần kêu kế tiếp; lịch đã lỡ thì là giờ đã hẹn.
  final DateTime at;

  /// [at] theo giờ treo tường để hiện chữ.
  final DateTime wall;
  final bool missed;
}

class ReminderGroups {
  const ReminderGroups({
    required this.next,
    required this.today,
    required this.missed,
    required this.upcoming,
  });

  /// Việc sắp kêu sớm nhất, hiện ở ô lớn; null nếu không còn việc nào.
  final ReminderEntry? next;

  /// Còn lại trong hôm nay, không gồm [next].
  final List<ReminderEntry> today;
  final List<ReminderEntry> missed;

  /// Từ ngày mai trở đi, kể cả lịch lặp; không gồm [next].
  final List<ReminderEntry> upcoming;

  bool get isEmpty =>
      next == null && today.isEmpty && missed.isEmpty && upcoming.isEmpty;
}

ReminderGroups groupReminders(
  List<Reminder> reminders, {
  required DateTime now,
  required WallClock clock,
}) {
  final today = <ReminderEntry>[];
  final upcoming = <ReminderEntry>[];
  final missed = <ReminderEntry>[];
  final todayWall = clock.wallTimeOf(now);

  for (final reminder in reminders.where((r) => !r.done)) {
    final next = nextOccurrenceOf(reminder, now, clock);
    final at = next ?? reminder.remindAt;
    final entry = ReminderEntry(
      reminder: reminder,
      at: at,
      wall: clock.wallTimeOf(at),
      missed: next == null,
    );
    if (entry.missed) {
      missed.add(entry);
    } else if (_sameDay(entry.wall, todayWall)) {
      today.add(entry);
    } else {
      upcoming.add(entry);
    }
  }

  for (final list in [today, upcoming, missed]) {
    list.sort((a, b) => a.at.compareTo(b.at));
  }
  // Mọi lịch hôm nay đều sớm hơn lịch các ngày sau
  final soonest = today.isNotEmpty ? today : upcoming;
  final next = soonest.isEmpty ? null : soonest.removeAt(0);
  return ReminderGroups(
    next: next,
    today: today,
    missed: missed,
    upcoming: upcoming,
  );
}

DateTime? nextOccurrenceOf(Reminder reminder, DateTime now, WallClock clock) =>
    nextOccurrence(
      remindAt: reminder.remindAt,
      repeat: reminder.repeat,
      after: now,
      timezone: clock.timezone,
    );

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
