import 'package:flutter/foundation.dart';

import '../recurrence/next_occurrence.dart';
import '../reminders/reminder.dart';
import 'alarm_gateway.dart';
import 'scheduled_alarm.dart';

const snoozeDuration = Duration(minutes: 10);
const testAlarmDelay = Duration(seconds: 10);

/// Mã dành riêng cho "Thử kêu"; mã của lịch tăng từ 1 nên không chạm tới.
const testAlarmId = 2000000000;
const testAlarmReminderId = 'alarm-test';

// Vừa tới giờ mà chuông chưa kịp lên thì chưa coi là lỡ, cũng chưa được hủy
const _ringGrace = Duration(minutes: 1);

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
      final limit = _now.subtract(_ringGrace);
      final missed = [
        for (final alarm in saved)
          if (alarm.id != testAlarmId &&
              !ringing.contains(alarm.id) &&
              alarm.at.isBefore(limit))
            alarm,
      ];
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
      final due =
          !alarm.at.isAfter(now) && now.difference(alarm.at) < _ringGrace;
      if (ringing.contains(alarm.id) ||
          due ||
          alarm.reminderId == testAlarmReminderId) {
        handled.add(alarm.reminderId);
        continue;
      }
      final reminder = byId[alarm.reminderId];
      if (reminder == null || !_keepsSnooze(alarm, reminder, now)) {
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

  bool _keepsSnooze(ScheduledAlarm alarm, Reminder reminder, DateTime now) =>
      alarm.snoozed &&
      alarm.at.isAfter(now) &&
      !reminder.done &&
      reminder.repeat == alarm.repeat &&
      reminder.remindAt.isAtSameMomentAs(alarm.remindAt);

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
        if (!rearm || alarm.repeat == Repeat.none) return;
        final now = _now;
        final next = nextOccurrence(
          remindAt: alarm.remindAt,
          repeat: alarm.repeat,
          after: alarm.at.isAfter(now) ? alarm.at : now,
          timezone: _timezone,
        );
        if (next != null) {
          await _gateway.set(alarm.copyWith(at: next, snoozed: false));
        }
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

/// Dùng khi bản lưu hỏng nên không có mã tự tăng. Nằm trong nửa trên của int32
/// để không trùng mã tự tăng; ổn định giữa các lần chạy.
int fallbackAlarmId(String reminderId) {
  var hash = 0x811c9dc5;
  for (final unit in reminderId.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
  }
  return 0x40000000 + (hash & 0x1fffffff);
}
