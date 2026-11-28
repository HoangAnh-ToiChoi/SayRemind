import 'package:flutter/foundation.dart';

import '../reminders/reminder.dart';
import 'alarm_gateway.dart';
import 'alarm_rules.dart';
import 'alarm_sync.dart';
import 'scheduled_alarm.dart';

export 'alarm_rules.dart'
    show fallbackAlarmId, testAlarmId, testAlarmReminderId;

const snoozeDuration = Duration(minutes: 10);
const testAlarmDelay = Duration(seconds: 10);

/// Chuông đã tắt nhưng chưa đặt được lần kêu sau.
class AlarmRearmException implements Exception {
  const AlarmRearmException();
}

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
      await syncAlarms(
        _gateway,
        reminders,
        alarmIds: _alarmIds,
        timezone: _timezone,
        now: _now,
        // Đã đăng xuất giữa chừng thì thôi
        isCancelled: () => generation != _generation,
      );
    });
  }

  /// Đặt lại các báo thức đang chờ để áp âm và kiểu báo mới, giữ nguyên giờ
  /// (kể cả lần Hoãn). [cleanUp] nhận các file âm còn được dùng.
  Future<void> rearm(Future<void> Function(Set<String> inUse) cleanUp) {
    final generation = _generation;
    return _enqueue(() async {
      bool isCancelled() => generation != _generation;
      if (isCancelled()) return;
      await rearmAlarms(_gateway, _now, isCancelled);
      await cleanUp(await _gateway.soundPaths());
    });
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

  Future<bool> hasRinging() async {
    await start();
    return (await _gateway.ringingIds()).isNotEmpty;
  }

  /// Chuông đang kêu của một lịch khác [reminderId]; null nếu không có.
  Future<ScheduledAlarm?> otherRinging(String reminderId) async {
    await start();
    final ringing = await _gateway.ringingIds();
    if (ringing.isEmpty) return null;
    for (final alarm in await _gateway.scheduled()) {
      if (alarm.reminderId != reminderId && ringing.contains(alarm.id)) {
        return alarm;
      }
    }
    return null;
  }

  /// Tắt mọi tiếng đang kêu khi không mở được màn của lịch. Đọc được lịch
  /// thì vẫn đặt lần lặp kế tiếp.
  Future<void> silenceRinging() => _enqueue(() async {
    final ringing = await _gateway.ringingIds();
    final known = await _readScheduled() ?? const [];
    for (final id in ringing) {
      await _gateway.stop(id);
      for (final alarm in known.where((alarm) => alarm.id == id)) {
        final next = followingAlarm(alarm, _now, _timezone);
        if (next != null) await trySetAlarm(_gateway, next);
      }
    }
  });

  // Danh sách hỏng không được chặn việc tắt chuông; null là không đọc được
  Future<List<ScheduledAlarm>?> _readScheduled() async {
    try {
      return await _gateway.scheduled();
    } on Object catch (error) {
      debugPrint('Không đọc được báo thức: ${error.runtimeType}');
      return null;
    }
  }

  /// Trả giờ sẽ kêu lại; null nếu báo thức đã bị hủy nên không đặt lại.
  Future<DateTime?> snooze(ScheduledAlarm alarm) async {
    final at = _now.add(snoozeDuration);
    final later = alarm.copyWith(at: at, snoozed: true);
    final kept = await _enqueue(() => _stopThenSet(alarm.id, later));
    return kept ? at : null;
  }

  /// Tắt chuông; lịch lặp thì đặt luôn lần kế tiếp. Trả false nếu báo thức đã
  /// bị hủy trước đó.
  Future<bool> finish(ScheduledAlarm alarm) => _enqueue(
    () => _stopThenSet(alarm.id, followingAlarm(alarm, _now, _timezone)),
  );

  // Tắt được chuông mà đặt lại hỏng thì ném lỗi riêng: bấm lại cũng vô ích,
  // màn báo thức phải cho người dùng rời đi
  Future<bool> _stopThenSet(int id, ScheduledAlarm? next) async {
    // Hỏi trước khi tắt vì tắt là xóa khỏi danh sách. Đang kêu vẫn còn trong
    // đó; không còn nghĩa là đã bị hủy (đăng xuất, xóa tài khoản)
    final known = await _readScheduled();
    await _gateway.stop(id);
    if (known != null && !known.any((alarm) => alarm.id == id)) return false;
    if (next == null) return true;
    try {
      if (known == null) throw StateError('Không rõ báo thức còn không');
      await _gateway.set(next);
    } on Object catch (error) {
      debugPrint('Không đặt lại được báo thức: ${error.runtimeType}');
      throw const AlarmRearmException();
    }
    return true;
  }

  Future<ScheduledAlarm> scheduleTest() async {
    final alarm = testAlarm(_now.add(testAlarmDelay));
    await _enqueue(() => _gateway.set(alarm));
    return alarm;
  }

  Future<void> cancelAll() {
    _generation++;
    return _enqueue(_gateway.stopAll);
  }

  // Chạy lần lượt để hai lần đồng bộ không đan vào nhau
  Future<T> _enqueue<T>(Future<T> Function() task) {
    final result = _queue.then((_) async {
      await start();
      return task();
    });
    _queue = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}
