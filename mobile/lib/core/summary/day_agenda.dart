import '../recurrence/next_occurrence.dart';
import '../recurrence/wall_clock.dart';
import '../reminders/reminder.dart';

/// Một lần kêu trong ngày; [wall] là giờ treo tường để hiện và đọc.
typedef AgendaEntry = ({Reminder reminder, DateTime at, DateTime wall});

/// Các việc chưa xong trong ngày [wallDay] (chỉ dùng năm, tháng, ngày), kể cả
/// giờ đã qua, xếp theo giờ.
List<AgendaEntry> agendaOn(
  List<Reminder> reminders,
  DateTime wallDay,
  WallClock clock,
) {
  DateTime midnight(int day) =>
      clock.toUtc(DateTime.utc(wallDay.year, wallDay.month, day));
  final start = midnight(wallDay.day);
  final end = midnight(wallDay.day + 1);
  final result = <AgendaEntry>[
    for (final reminder in reminders.where((r) => !r.done))
      for (final at in occurrencesBetween(
        remindAt: reminder.remindAt,
        repeat: reminder.repeat,
        from: start,
        to: end,
        timezone: clock.timezone,
      ))
        (reminder: reminder, at: at, wall: clock.wallTimeOf(at)),
  ];
  return result..sort((a, b) => a.at.compareTo(b.at));
}
