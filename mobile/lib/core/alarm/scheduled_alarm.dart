import 'dart:convert';

import '../recurrence/next_occurrence.dart';
import '../reminders/reminder.dart';

/// Báo thức đang đặt trên máy. Mang đủ dữ liệu để màn báo thức, Hoãn và đặt
/// lần kế tiếp chạy được khi mất mạng hoặc phiên đã hết hạn.
class ScheduledAlarm {
  const ScheduledAlarm({
    required this.id,
    required this.reminderId,
    required this.at,
    required this.title,
    required this.remindAt,
    this.repeat = Repeat.none,
    this.note,
    this.snoozed = false,
  });

  factory ScheduledAlarm.forReminder(
    Reminder reminder, {
    required int id,
    required DateTime at,
    bool snoozed = false,
  }) => ScheduledAlarm(
    id: id,
    reminderId: reminder.id,
    at: at,
    title: reminder.title,
    note: reminder.note,
    remindAt: reminder.remindAt,
    repeat: reminder.repeat,
    snoozed: snoozed,
  );

  /// Mã số của package `alarm`.
  final int id;
  final String reminderId;

  /// Lúc chuông kêu (UTC).
  final DateTime at;
  final String title;
  final String? note;

  /// Giờ gốc của lịch (UTC), để tính lần lặp kế tiếp.
  final DateTime remindAt;
  final Repeat repeat;
  final bool snoozed;

  ScheduledAlarm copyWith({DateTime? at, bool? snoozed}) => ScheduledAlarm(
    id: id,
    reminderId: reminderId,
    at: at ?? this.at,
    title: title,
    note: note,
    remindAt: remindAt,
    repeat: repeat,
    snoozed: snoozed ?? this.snoozed,
  );

  String toPayload() => jsonEncode({
    'reminderId': reminderId,
    'title': title,
    'note': note,
    'remindAt': remindAt.toIso8601String(),
    'repeat': repeat.name,
    'snoozed': snoozed,
  });

  /// null nếu payload không phải do app này ghi.
  static ScheduledAlarm? fromPayload(
    String? payload, {
    required int id,
    required DateTime at,
  }) {
    if (payload == null) return null;
    try {
      final json = jsonDecode(payload);
      if (json case {
        'reminderId': final String reminderId,
        'title': final String title,
        'remindAt': final String remindAt,
        'repeat': final String repeat,
      }) {
        final note = json['note'];
        return ScheduledAlarm(
          id: id,
          reminderId: reminderId,
          at: at.toUtc(),
          title: title,
          note: note is String ? note : null,
          remindAt: DateTime.parse(remindAt).toUtc(),
          repeat: Repeat.values.asNameMap()[repeat] ?? Repeat.none,
          snoozed: json['snoozed'] == true,
        );
      }
      return null;
    } on FormatException {
      return null;
    }
  }
}
