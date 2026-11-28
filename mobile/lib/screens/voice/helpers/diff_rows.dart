import '../../../core/format/date_labels.dart';
import '../../../core/recurrence/wall_clock.dart';
import '../../../core/reminders/reminder.dart';
import '../../../core/reminders/reminder_draft.dart';

const emptyValue = '(trống)';

typedef DiffRow = ({String label, String before, String after, bool changed});

/// Các dòng của bảng "cũ → mới": luôn có nội dung, ngày, giờ để người dùng
/// thấy trọn lịch sau khi sửa; lặp lại và ghi chú chỉ hiện khi đổi.
List<DiffRow> diffRows(Reminder old, ReminderDraft after, WallClock clock) {
  final before = clock.wallTimeOf(old.remindAt);
  final next = clock.wallTimeOf(after.remindAt);
  final optional = [
    _row('Lặp lại', repeatLabel(old.repeat), repeatLabel(after.repeat)),
    _row('Ghi chú', old.note ?? emptyValue, after.note ?? emptyValue),
  ];
  return [
    _row('Nội dung', old.title, after.title),
    _row('Ngày', dateLabel(before), dateLabel(next)),
    _row('Giờ', timeLabel(before), timeLabel(next)),
    for (final row in optional)
      if (row.changed) row,
  ];
}

DiffRow _row(String label, String before, String after) =>
    (label: label, before: before, after: after, changed: before != after);
