// Luật thuần của báo thức: không chạm máy, để scheduler chỉ còn việc ra lệnh.
import '../recurrence/next_occurrence.dart';
import '../reminders/reminder.dart';
import 'scheduled_alarm.dart';

/// Mã dành riêng cho "Thử kêu"; mã của lịch tăng từ 1 nên không chạm tới.
const testAlarmId = 2000000000;
const testAlarmReminderId = 'alarm-test';

// Vừa tới giờ mà chuông chưa kịp lên thì chưa coi là lỡ, cũng chưa được hủy
const _ringGrace = Duration(minutes: 1);

/// Mã thông báo "lỡ hẹn". Mã báo thức đều dương và chuông đang kêu dùng đúng mã
/// đó cho thông báo của nó, nên lỡ hẹn lấy dải âm để không đè nhau.
int missedNotificationId(int alarmId) => -alarmId;

/// Chuông của nút "Thử kêu".
ScheduledAlarm testAlarm(DateTime at) => ScheduledAlarm(
  id: testAlarmId,
  reminderId: testAlarmReminderId,
  at: at,
  remindAt: at,
  title: 'Thử báo thức',
  note: 'Nghe được chuông này là máy đã sẵn sàng.',
);

/// Báo thức đang kêu, vừa tới giờ, hoặc đang xếp hàng: không được đụng vào.
/// Máy xếp hàng báo thức tới giờ lúc đang có chuông khác kêu và không liệt kê
/// nó trong [ringing], nên khi có chuông thì mọi cái đã tới giờ đều phải giữ.
bool isInFlight(ScheduledAlarm alarm, Set<int> ringing, DateTime now) {
  if (ringing.contains(alarm.id)) return true;
  if (alarm.at.isAfter(now)) return false;
  return ringing.isNotEmpty || now.difference(alarm.at) < _ringGrace;
}

/// Các lịch đã qua giờ mà chưa kêu, trong danh sách lưu lúc mở app.
List<ScheduledAlarm> missedAlarms(
  List<ScheduledAlarm> saved,
  Set<int> ringing,
  DateTime now,
) {
  // Có chuông đang kêu thì cái quá giờ có thể đang xếp hàng, chưa phải lỡ
  if (ringing.isNotEmpty) return const [];
  final limit = now.subtract(_ringGrace);
  return [
    for (final alarm in saved)
      if (alarm.id != testAlarmId && alarm.at.isBefore(limit)) alarm,
  ];
}

/// Lần Hoãn còn hiệu lực khi lịch chưa xong và chưa bị đổi giờ, kiểu lặp.
bool keepsSnooze(ScheduledAlarm alarm, Reminder reminder, DateTime now) =>
    alarm.snoozed &&
    alarm.at.isAfter(now) &&
    !reminder.done &&
    reminder.repeat == alarm.repeat &&
    reminder.remindAt.isAtSameMomentAs(alarm.remindAt);

/// Lần kêu sau [alarm] của lịch lặp; null nếu lịch không lặp.
ScheduledAlarm? followingAlarm(
  ScheduledAlarm alarm,
  DateTime now,
  String timezone,
) {
  if (alarm.repeat == Repeat.none) return null;
  final next = nextOccurrence(
    remindAt: alarm.remindAt,
    repeat: alarm.repeat,
    after: alarm.at.isAfter(now) ? alarm.at : now,
    timezone: timezone,
  );
  return next == null ? null : alarm.copyWith(at: next, snoozed: false);
}

/// Dùng khi bản lưu hỏng nên không có mã tự tăng. Nằm trong nửa trên của int32
/// để không trùng mã tự tăng; ổn định giữa các lần chạy.
int fallbackAlarmId(String reminderId) {
  var hash = 0x811c9dc5;
  for (final unit in reminderId.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
  }
  return 0x40000000 + (hash & 0x1fffffff);
}
