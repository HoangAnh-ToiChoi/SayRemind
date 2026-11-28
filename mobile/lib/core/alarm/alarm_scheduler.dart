import 'package:flutter/foundation.dart';

import '../recurrence/next_occurrence.dart';
import '../reminders/reminder.dart';
import 'alarm_gateway.dart';
import 'alarm_rules.dart';
import 'scheduled_alarm.dart';

export 'alarm_rules.dart'
    show fallbackAlarmId, testAlarmId, testAlarmReminderId;

const snoozeDuration = Duration(minutes: 10);
const testAlarmDelay = Duration(seconds: 10);

/// Luật đặt báo thức. Mỗi lịch chỉ đặt một lần kêu kế tiếp.
class AlarmScheduler {
  AlarmScheduler({
    required this._gateway,
    required this._alarmIds,
    required this._timezone,
    required this._clock,
  });

  final AlarmGateway _gateway;
  final Future<Map<String, int>> Function() _alarmIds;
  final String _timezone;
  final DateTime Function() _clock;

  Future<List<ScheduledAlarm>>? _started;
  Future<void> _queue = Future.value();
  // Tăng khi hủy hết: lệnh đồng bộ xếp hàng trước đó không được đặt lại
  int _generation = 0;

  Stream<ScheduledAlarm> get onRing => _gateway.onRing;

  DateTime get _now => _clock().toUtc();

  /// Khởi động và trả các lịch đã lỡ. Gọi nhiều lần vẫn chỉ chạy một lần.
  Future<List<ScheduledAlarm>> start() => _started ??= _start();

  Future<List<ScheduledAlarm>> _start() async {
    try {
      final saved = await _gateway.start();
      final ringing = await _gateway.ringingIds();
      final missed = missedAlarms(saved, ringing, _now);
      // Bỏ khỏi máy để lần mở sau không báo lại
      for (final alarm in missed) {
        await _gateway.stop(alarm.id);
      }
      return missed;
    } on Exception catch (error) {
      debugPrint('Không khởi động được báo thức: ${error.runtimeType}');
      return const [];
    }
  }

  /// Hủy rồi đặt lại theo [reminders]. Giữ nguyên chuông đang kêu, chuông thử
  /// và lần Hoãn của lịch chưa bị đổi giờ.
  Future<void> syncAll(List<Reminder> reminders) {
    final generation = _generation;
    return _enqueue(() async {
      if (generation != _generation) return;
      final handled = await _clearOutdated(reminders);
      final ids = await _alarmIds();
      final now = _now;
      for (final reminder in reminders) {
        if (reminder.done || handled.contains(reminder.id)) continue;
        final at = nextOccurrence(
          remindAt: reminder.remindAt,
          repeat: reminder.repeat,
          after: now,
          timezone: _timezone,
        );
        if (at == null) continue;
        // Đã đăng xuất giữa chừng thì thôi
        if (generation != _generation) return;
        await _trySet(
          ScheduledAlarm.forReminder(
            reminder,
            id: ids[reminder.id] ?? fallbackAlarmId(reminder.id),
            at: at,
          ),
        );
      }
    });
  }

  /// Hủy báo thức cũ; trả id các lịch không cần đặt lại.
  Future<Set<String>> _clearOutdated(List<Reminder> reminders) async {
    final ringing = await _gateway.ringingIds();
    final byId = {for (final r in reminders) r.id: r};
    final now = _now;
    final handled = <String>{};

    for (final alarm in await _gateway.scheduled()) {
      if (isInFlight(alarm, ringing, now) ||
          alarm.reminderId == testAlarmReminderId) {
        handled.add(alarm.reminderId);
        continue;
      }
      final reminder = byId[alarm.reminderId];
      if (reminder == null || !keepsSnooze(alarm, reminder, now)) {
        await _gateway.stop(alarm.id);
        continue;
      }
      handled.add(alarm.reminderId);
      // Đặt lại để tiêu đề, ghi chú mới được cập nhật
      await _trySet(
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

  /// Báo thức của [reminderId] đang kêu hoặc đã tới giờ; null nếu không có.
  Future<ScheduledAlarm?> findActive(String reminderId) async {
    await start();
    final ringing = await _gateway.ringingIds();
    for (final alarm in await _gateway.scheduled()) {
      if (alarm.reminderId == reminderId &&
          (ringing.contains(alarm.id) || !alarm.at.isAfter(_now))) {
        return alarm;
      }
    }
    return null;
  }

  Future<void> snooze(ScheduledAlarm alarm) => _enqueue(() async {
    await _gateway.stop(alarm.id);
    await _gateway.set(
      alarm.copyWith(at: _now.add(snoozeDuration), snoozed: true),
    );
  });

  /// Tắt chuông. [rearm] và lịch lặp thì đặt luôn lần kế tiếp.
  Future<void> finish(ScheduledAlarm alarm, {required bool rearm}) =>
      _enqueue(() async {
        await _gateway.stop(alarm.id);
        if (!rearm) return;
        final next = followingAlarm(alarm, _now, _timezone);
        if (next != null) await _gateway.set(next);
      });

  Future<ScheduledAlarm> scheduleTest() async {
    final at = _now.add(testAlarmDelay);
    final alarm = ScheduledAlarm(
      id: testAlarmId,
      reminderId: testAlarmReminderId,
      at: at,
      remindAt: at,
      title: 'Thử báo thức',
      note: 'Nghe được chuông này là máy đã sẵn sàng.',
    );
    await _enqueue(() => _gateway.set(alarm));
    return alarm;
  }

  Future<void> cancelAll() {
    _generation++;
    return _enqueue(_gateway.stopAll);
  }

  // Một lịch đặt hỏng không được làm mất báo thức của các lịch còn lại
  Future<void> _trySet(ScheduledAlarm alarm) async {
    try {
      await _gateway.set(alarm);
    } on Object catch (error) {
      debugPrint('Không đặt được báo thức: ${error.runtimeType}');
    }
  }

  // Chạy lần lượt để hai lần đồng bộ không đan vào nhau
  Future<void> _enqueue(Future<void> Function() task) {
    final result = _queue.then((_) async {
      await start();
      await task();
    });
    _queue = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}
