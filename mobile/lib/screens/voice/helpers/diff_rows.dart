import '../../../core/format/date_labels.dart';
import '../../../core/recurrence/wall_clock.dart';
import '../../../core/reminders/reminder.dart';
import '../../../core/reminders/reminder_draft.dart';

const emptyValue = '(trống)';

const titleRow = 'Nội dung';
const dateRow = 'Ngày';
const timeRow = 'Giờ';
const repeatRow = 'Lặp lại';
const noteRow = 'Ghi chú';

typedef DiffRow = ({String label, String before, String after, bool changed});

/// Các dòng "cũ → mới" của thẻ sửa: luôn có nội dung, ngày, giờ, lặp lại để
/// người dùng thấy trọn lịch sau khi sửa; ghi chú chỉ có khi đổi. [today] là
/// giờ treo tường hiện tại.
List<DiffRow> diffRows(
  Reminder old,
  ReminderDraft after,
  WallClock clock,
  DateTime today,
) {
  final before = clock.wallTimeOf(old.remindAt);
  final next = clock.wallTimeOf(after.remindAt);
  final note = _row(noteRow, old.note ?? emptyValue, after.note ?? emptyValue);
  return [
    _row(titleRow, old.title, after.title),
    _row(
      dateRow,
      weekdayDateLabel(before, today),
      weekdayDateLabel(next, today),
    ),
    _row(timeRow, timeLabel(before), timeLabel(next)),
    _row(repeatRow, repeatLabel(old.repeat), repeatLabel(after.repeat)),
    if (note.changed) note,
  ];
}

DiffRow _row(String label, String before, String after) =>
    (label: label, before: before, after: after, changed: before != after);
