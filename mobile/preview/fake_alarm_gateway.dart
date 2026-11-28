import 'dart:async';

import 'package:sayremind/core/alarm/alarm_gateway.dart';
import 'package:sayremind/core/alarm/scheduled_alarm.dart';

/// Báo thức trong bộ nhớ cho test: không tự kêu, gọi [ring] để cho kêu.
class MemoryAlarmGateway implements AlarmGateway {
  MemoryAlarmGateway([Iterable<ScheduledAlarm> saved = const []]) {
    for (final alarm in saved) {
      alarms[alarm.id] = alarm;
    }
  }

  final Map<int, ScheduledAlarm> alarms = {};
  final Set<int> ringing = {};

  /// Các lệnh đã nhận, ví dụ `set 1`, `stop 1`, `stopAll`.
  final List<String> calls = [];

  /// File âm mà test coi là còn được báo thức nào đó dùng.
  final Set<String> soundsInUse = {};

  /// Giả lập máy không đọc được danh sách báo thức.
  var failReads = false;

  final _rings = StreamController<ScheduledAlarm>.broadcast();

  @override
  Future<List<ScheduledAlarm>> start() async => alarms.values.toList();

  @override
  Future<List<ScheduledAlarm>> scheduled() async {
    if (failReads) throw StateError('Không đọc được báo thức');
    return alarms.values.toList();
  }

  @override
  Future<Set<String>> soundPaths() async => {...soundsInUse};

  @override
  Future<Set<int>> ringingIds() async => {...ringing};

  @override
  Future<void> set(ScheduledAlarm alarm) async {
    calls.add('set ${alarm.id}');
    ringing.remove(alarm.id);
    alarms[alarm.id] = alarm;
  }

  @override
  Future<void> stop(int id) async {
    calls.add('stop $id');
    ringing.remove(id);
    alarms.remove(id);
  }

  @override
  Future<void> stopAll() async {
    calls.add('stopAll');
    ringing.clear();
    alarms.clear();
  }

  void ring(int id) {
    final alarm = alarms[id];
    if (alarm == null) return;
    ringing.add(id);
    _rings.add(alarm);
  }

  /// Giống bản thật: người nghe mới nhận cả chuông đang kêu.
  @override
  Stream<ScheduledAlarm> get onRing => Stream.multi((listener) {
    final subscription = _rings.stream.listen(listener.add);
    listener.onCancel = subscription.cancel;
    for (final id in ringing) {
      final alarm = alarms[id];
      if (alarm != null) listener.add(alarm);
    }
  });
}

/// Bản xem thử: tới giờ thì tự kêu bằng Timer (trình duyệt không phát chuông).
class PreviewAlarmGateway extends MemoryAlarmGateway {
  PreviewAlarmGateway({ScheduledAlarm? alreadyRinging})
    : super([?alreadyRinging]) {
    if (alreadyRinging != null) ringing.add(alreadyRinging.id);
  }

  final Map<int, Timer> _timers = {};

  @override
  Future<void> set(ScheduledAlarm alarm) async {
    await super.set(alarm);
    _timers.remove(alarm.id)?.cancel();
    final wait = alarm.at.difference(DateTime.now());
    // Trình duyệt không hẹn giờ được quá xa; phiên xem thử cũng không cần
    if (wait > const Duration(days: 1)) return;
    _timers[alarm.id] = Timer(wait, () => ring(alarm.id));
  }

  @override
  Future<void> stop(int id) async {
    _timers.remove(id)?.cancel();
    await super.stop(id);
  }

  @override
  Future<void> stopAll() async {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    await super.stopAll();
  }
}
