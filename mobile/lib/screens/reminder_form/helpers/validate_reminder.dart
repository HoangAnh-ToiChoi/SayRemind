import '../../../core/recurrence/next_occurrence.dart';
import '../../../core/reminders/reminder.dart';
import '../../../core/reminders/reminder_draft.dart';

const titleMaxLength = 120;
const noteMaxLength = 500;

const emptyTitleError = 'Nhập nội dung lịch.';
const pastTimeError = 'Giờ này đã qua. Chọn giờ ở tương lai.';

/// Lỗi gắn với từng ô; null là ô đó hợp lệ.
typedef ReminderErrors = ({String? title, String? time});

/// Cùng luật với server: chỉ kiểm quá khứ cho lịch một lần, và khi sửa thì
/// chỉ kiểm nếu người dùng đổi giờ hoặc kiểu lặp.
ReminderErrors validateReminder(
  ReminderDraft draft, {
  required DateTime now,
  Reminder? original,
}) {
  final timeChanged =
      original == null ||
      !draft.remindAt.isAtSameMomentAs(original.remindAt) ||
      draft.repeat != original.repeat;
  final inPast = draft.repeat == Repeat.none && !draft.remindAt.isAfter(now);
  return (
    title: draft.title.trim().isEmpty ? emptyTitleError : null,
    time: timeChanged && inPast ? pastTimeError : null,
  );
}
