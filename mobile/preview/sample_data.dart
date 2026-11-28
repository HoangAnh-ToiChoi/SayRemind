// Dữ liệu mẫu đúng dạng backend trả về. Giờ tính theo lúc gọi để
// luôn có lịch sắp tới.
import 'package:sayremind/core/alarm/scheduled_alarm.dart';
import 'package:sayremind/core/reminders/reminder.dart';

const sampleUser = {
  'id': 'preview-user',
  'email': 'nguoidung@example.com',
  'full_name': 'Nguyễn Văn An',
  'avatar_url': null,
};

/// Đường dẫn ảnh giả cho `?avatar=`; không bao giờ được tải qua mạng.
const sampleAvatarUrl = 'https://preview.invalid/avatar.png';

/// Người dùng mẫu, kèm đường dẫn ảnh khi [hasAvatar].
Map<String, Object?> sampleUserWith({required bool hasAvatar}) => {
  ...sampleUser,
  'avatar_url': hasAvatar ? sampleAvatarUrl : null,
};

const sampleSettings = {
  'summary_time': '07:00',
  'summary_enabled': true,
  'timezone': 'Asia/Ho_Chi_Minh',
};

List<Map<String, Object?>> sampleReminders(DateTime now) => [
  _reminder(1, 'Uống thuốc huyết áp', now, const Duration(hours: 1), 'daily'),
  _reminder(
    2,
    'Họp nhóm đồ án',
    now,
    const Duration(hours: 3),
    'weekly',
    note: 'Mang theo bản vẽ giao diện',
  ),
  _reminder(3, 'Gọi điện cho mẹ', now, const Duration(days: 1), 'none'),
  _reminder(
    4,
    'Đóng tiền điện, tiền nước và tiền mạng của phòng trọ trước khi bị cắt',
    now,
    const Duration(days: 5),
    'monthly',
  ),
];

/// Báo thức đang kêu cho `?ring=1`: chính lịch mẫu đầu tiên.
ScheduledAlarm sampleRingingAlarm(DateTime now) {
  final reminder = Reminder.fromJson(sampleReminders(now).first);
  return ScheduledAlarm.forReminder(reminder, id: 999, at: now.toUtc());
}

Map<String, Object?> _reminder(
  int id,
  String title,
  DateTime now,
  Duration after,
  String repeat, {
  String? note,
}) {
  final at = now.add(after).toUtc().toIso8601String();
  return {
    'id': '00000000-0000-4000-8000-00000000000$id',
    'user_id': sampleUser['id'],
    'title': title,
    'note': note,
    'remind_at': at,
    'repeat': repeat,
    'done': false,
    'created_at': now.toUtc().toIso8601String(),
    'updated_at': now.toUtc().toIso8601String(),
    'next_at': at,
  };
}
