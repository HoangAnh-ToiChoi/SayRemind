// Đặt lại báo thức trên máy cho khớp danh sách lịch.
import 'package:flutter/foundation.dart';

import '../recurrence/next_occurrence.dart';
import '../reminders/reminder.dart';
import 'alarm_gateway.dart';
import 'alarm_rules.dart';
import 'scheduled_alarm.dart';

Future<void> syncAlarms(
  AlarmGateway gateway,
  List<Reminder> reminders, {
  required Future<Map<String, int>> Function() alarmIds,
  required String timezone,
  required DateTime now,
  required bool Function() isCancelled,
}) async {
  final handled = await _clearOutdated(gateway, reminders, now);
  final ids = await alarmIds();
  for (final reminder in reminders) {
    if (reminder.done || handled.contains(reminder.id)) continue;
    final at = nextOccurrence(
      remindAt: reminder.remindAt,
      repeat: reminder.repeat,
      after: now,
      timezone: timezone,
    );
    if (at == null) continue;
    if (isCancelled()) return;
    await trySetAlarm(
      gateway,
      ScheduledAlarm.forReminder(
        reminder,
        id: ids[reminder.id] ?? fallbackAlarmId(reminder.id),
        at: at,
      ),
    );
  }
}

// Sát giờ quá thì đặt lại có thể làm lỡ hoặc cắt ngang chuông
const _rearmMargin = Duration(seconds: 5);

/// Đặt lại đúng giờ cũ mọi báo thức còn đủ xa. Chuông đang kêu, đang xếp hàng
/// (đã tới giờ) và sắp kêu được để yên.
Future<void> rearmAlarms(
  AlarmGateway gateway,
  DateTime now,
  bool Function() isCancelled,
) async {
  final ringing = await gateway.ringingIds();
  for (final alarm in await gateway.scheduled()) {
    if (isCancelled()) return;
    if (ringing.contains(alarm.id)) continue;
    if (alarm.at.difference(now) < _rearmMargin) continue;
    await trySetAlarm(gateway, alarm);
  }
}

/// Hủy báo thức cũ; trả id các lịch không cần đặt lại.
Future<Set<String>> _clearOutdated(
  AlarmGateway gateway,
  List<Reminder> reminders,
  DateTime now,
) async {
  final ringing = await gateway.ringingIds();
  final byId = {for (final r in reminders) r.id: r};
  final handled = <String>{};

  for (final alarm in await gateway.scheduled()) {
    if (isInFlight(alarm, ringing, now) ||
        alarm.reminderId == testAlarmReminderId) {
      handled.add(alarm.reminderId);
      continue;
    }
    final reminder = byId[alarm.reminderId];
    if (reminder == null || !keepsSnooze(alarm, reminder, now)) {
      await gateway.stop(alarm.id);
      continue;
    }
    handled.add(alarm.reminderId);
    // Đặt lại để tiêu đề, ghi chú mới được cập nhật
    await trySetAlarm(
      gateway,
      ScheduledAlarm.forReminder(
        reminder,
        id: alarm.id,
        at: alarm.at,
        snoozed: true,
      ),
    );
  }
  return handled;
}

/// Một lịch đặt hỏng không được làm mất báo thức của các lịch còn lại.
Future<void> trySetAlarm(AlarmGateway gateway, ScheduledAlarm alarm) async {
  try {
    await gateway.set(alarm);
  } on Object catch (error) {
    debugPrint('Không đặt được báo thức: ${error.runtimeType}');
  }
}
