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
    required this.today,
    required this.upcoming,
    required this.repeatingOrMissed,
    required this.next,
  });

  final List<ReminderEntry> today;
  final List<ReminderEntry> upcoming;

  /// Lịch đã lỡ đứng trước, sau đó là lịch lặp không kêu hôm nay.
  final List<ReminderEntry> repeatingOrMissed;

  /// Việc sắp kêu sớm nhất, null nếu không còn việc nào.
  final ReminderEntry? next;

  bool get isEmpty =>
      today.isEmpty && upcoming.isEmpty && repeatingOrMissed.isEmpty;

  String get lastTitle {
    final missed = repeatingOrMissed.any((e) => e.missed);
    final repeating = repeatingOrMissed.any((e) => !e.missed);
    if (missed && repeating) return 'Lặp lại hoặc đã lỡ';
    return missed ? 'Đã lỡ' : 'Lặp lại';
  }
}

ReminderGroups groupReminders(
  List<Reminder> reminders, {
  required DateTime now,
  required WallClock clock,
}) {
  final today = <ReminderEntry>[];
  final upcoming = <ReminderEntry>[];
  final missed = <ReminderEntry>[];
  final repeating = <ReminderEntry>[];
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
    } else if (reminder.repeat == Repeat.none) {
      upcoming.add(entry);
    } else {
      repeating.add(entry);
    }
  }

  for (final list in [today, upcoming, missed, repeating]) {
    list.sort((a, b) => a.at.compareTo(b.at));
  }
  final future = [...today, ...upcoming, ...repeating]
    ..sort((a, b) => a.at.compareTo(b.at));
  return ReminderGroups(
    today: today,
    upcoming: upcoming,
    repeatingOrMissed: [...missed, ...repeating],
    next: future.firstOrNull,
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
