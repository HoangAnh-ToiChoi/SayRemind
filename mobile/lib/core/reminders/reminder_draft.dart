import '../recurrence/next_occurrence.dart';
import 'reminder.dart';

/// Nội dung người dùng nhập, chưa lưu.
class ReminderDraft {
  const ReminderDraft({
    required this.title,
    required this.remindAt,
    this.repeat = Repeat.none,
    this.note,
  });

  final String title;
  final DateTime remindAt;
  final Repeat repeat;
  final String? note;

  Map<String, Object?> toJson() => {
    'title': title,
    'note': note,
    'remind_at': remindAt.toUtc().toIso8601String(),
    'repeat': repeat.name,
  };

  /// Chỉ các trường đã đổi so với [original]. Không gửi kèm giờ cũ vì server
  /// sẽ từ chối giờ đã qua dù người dùng chỉ sửa nội dung.
  Map<String, Object?> changesFrom(Reminder original) {
    final before = ReminderDraft(
      title: original.title,
      remindAt: original.remindAt,
      repeat: original.repeat,
      note: original.note,
    ).toJson();
    return {
      for (final entry in toJson().entries)
        if (entry.value != before[entry.key]) entry.key: entry.value,
    };
  }
}
