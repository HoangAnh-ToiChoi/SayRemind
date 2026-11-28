import '../../../core/recurrence/next_occurrence.dart';

/// Đang gửi gì lên server.
enum FormAction { save, delete }

class ReminderFormState {
  const ReminderFormState({
    required this.title,
    required this.note,
    required this.wall,
    required this.repeat,
    this.busy,
    this.titleError,
    this.timeError,
    this.submitError,
    this.failed,
  });

  final String title;
  final String note;

  /// Ngày giờ đang chọn, theo giờ treo tường.
  final DateTime wall;
  final Repeat repeat;
  final FormAction? busy;
  final String? titleError;
  final String? timeError;

  /// Lỗi khi gửi (mất mạng, server), kèm [failed] để thử lại đúng việc.
  final String? submitError;
  final FormAction? failed;

  /// Mọi lỗi đều bị xóa trừ khi truyền lại: đổi gì cũng là thử lại từ đầu.
  ReminderFormState copyWith({
    String? title,
    String? note,
    DateTime? wall,
    Repeat? repeat,
    FormAction? busy,
    String? titleError,
    String? timeError,
    String? submitError,
    FormAction? failed,
  }) => ReminderFormState(
    title: title ?? this.title,
    note: note ?? this.note,
    wall: wall ?? this.wall,
    repeat: repeat ?? this.repeat,
    busy: busy,
    titleError: titleError,
    timeError: timeError,
    submitError: submitError,
    failed: failed,
  );
}
