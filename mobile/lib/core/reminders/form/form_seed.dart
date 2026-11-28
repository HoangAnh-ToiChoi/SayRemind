import '../manual_entry.dart';
import '../reminder.dart';
import '../reminder_draft.dart';
import 'validate_reminder.dart';

/// Giá trị mở form. [original] là lịch đang sửa (null là tạo mới), [initial] là
/// đề xuất của AI, [entry] là câu nói đem sang form tay.
typedef FormSeed = ({
  Reminder? original,
  ReminderDraft? initial,
  ManualEntry? entry,
});

/// Nội dung các ô lúc vừa mở. [defaultTime] dùng khi không nguồn nào có giờ.
ReminderDraft openingDraft(FormSeed seed, DateTime defaultTime) {
  final proposed = seed.initial;
  if (proposed != null) return proposed;
  final existing = seed.original;
  if (existing != null) {
    return ReminderDraft(
      title: existing.title,
      note: existing.note,
      remindAt: existing.remindAt,
      repeat: existing.repeat,
    );
  }
  // Câu dài hơn ô nội dung thì ghi chú giữ cả câu, không mất chữ nào
  final text = seed.entry?.text.trim() ?? '';
  final long = text.length > titleMaxLength;
  return ReminderDraft(
    title: long ? _clip(text, titleMaxLength) : text,
    note: long ? _clip(text, noteMaxLength) : null,
    remindAt: defaultTime,
  );
}

String _clip(String text, int length) =>
    text.length > length ? text.substring(0, length) : text;
