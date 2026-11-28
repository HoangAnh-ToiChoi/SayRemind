import '../recurrence/next_occurrence.dart';

/// Một lịch nhắc, cùng các cột với bảng ở server. [remindAt] luôn là UTC.
class Reminder {
  const Reminder({
    required this.id,
    required this.title,
    required this.remindAt,
    this.repeat = Repeat.none,
    this.note,
    this.done = false,
    this.userId,
    this.createdAt,
    this.updatedAt,
  });

  /// Nhận cả JSON của server lẫn dòng trong bản lưu (done là 0/1).
  /// Ném [FormatException] khi thiếu hoặc sai kiểu.
  factory Reminder.fromJson(Map<Object?, Object?> json) {
    if (json case {
      'id': final String id,
      'title': final String title,
      'remind_at': final String remindAt,
      'repeat': final String repeat,
    }) {
      final kind = Repeat.values.asNameMap()[repeat];
      if (kind == null) throw FormatException('repeat lạ: $repeat');
      return Reminder(
        id: id,
        title: title,
        remindAt: DateTime.parse(remindAt).toUtc(),
        repeat: kind,
        note: _text(json['note']),
        done: json['done'] == true || json['done'] == 1,
        userId: _text(json['user_id']),
        createdAt: _text(json['created_at']),
        updatedAt: _text(json['updated_at']),
      );
    }
    throw const FormatException('Lịch nhắc thiếu trường bắt buộc');
  }

  final String id;
  final String title;
  final DateTime remindAt;
  final Repeat repeat;
  final String? note;
  final bool done;
  final String? userId;
  final String? createdAt;
  final String? updatedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'user_id': userId,
    'title': title,
    'note': note,
    'remind_at': remindAt.toIso8601String(),
    'repeat': repeat.name,
    'done': done,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  static String? _text(Object? value) => value is String ? value : null;
}
