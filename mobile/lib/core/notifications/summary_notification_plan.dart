// Tính trước các thông báo tóm tắt buổi sáng. Nội dung của một thông báo là cố
// định, nên mỗi ngày một thông báo riêng với việc của đúng ngày đó.
import '../recurrence/wall_clock.dart';
import '../reminders/reminder.dart';
import '../settings/user_settings.dart';
import '../summary/day_agenda.dart';
import '../summary/summary_text.dart';

/// Đặt trước ngần này ngày; mở app hoặc danh sách đổi thì đặt tiếp.
const summaryDaysAhead = 14;

/// Chạm thông báo mang chuỗi này thì về màn danh sách.
const summaryPayload = 'morning_summary';

// Dải riêng nằm trên mã chuông thử (2000000000). Mã báo thức của lịch đều thấp
// hơn, mã "lỡ hẹn" thì âm, nên không đè nhau
const _firstId = 2100000000;
// Lớn hơn số ngày đặt trước để mã của hôm nay không trùng ngày nào sắp đặt
const _idSlots = 28;

bool isSummaryNotificationId(int id) =>
    id >= _firstId && id < _firstId + _idSlots;

typedef SummaryNotification = ({
  int id,
  DateTime at,
  String title,
  String body,
});

List<SummaryNotification> planSummaryNotifications(
  List<Reminder> reminders, {
  required UserSettings settings,
  required DateTime now,
  required WallClock clock,
}) {
  if (!settings.summaryEnabled) return const [];
  final today = clock.wallTimeOf(now);
  final plan = <SummaryNotification>[];
  for (var offset = 0; plan.length < summaryDaysAhead; offset++) {
    final wall = DateTime.utc(
      today.year,
      today.month,
      today.day + offset,
      settings.summaryHour,
      settings.summaryMinute,
    );
    final at = clock.toUtc(wall);
    if (!at.isAfter(now)) continue;
    final content = summaryNotificationContent(
      agendaOn(reminders, wall, clock),
    );
    final epochDay = wall.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    plan.add((
      id: _firstId + epochDay % _idSlots,
      at: at,
      title: content.title,
      body: content.body,
    ));
  }
  return plan;
}
