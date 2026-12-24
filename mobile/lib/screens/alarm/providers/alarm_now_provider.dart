import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_providers.dart';

// Hoãn thường kêu lại giữa phút: nhịp 15 giây của nowProvider sẽ sang phút
// trễ, lệch với đồng hồ của máy
const _tick = Duration(seconds: 1);

/// Giờ hiện tại của màn báo thức, làm tròn xuống phút nên màn chỉ vẽ lại khi
/// sang phút mới.
final alarmNowProvider = NotifierProvider.autoDispose<AlarmNow, DateTime>(
  AlarmNow.new,
);

class AlarmNow extends Notifier<DateTime> {
  @override
  DateTime build() {
    final clock = ref.watch(clockProvider);
    final timer = Timer.periodic(_tick, (_) => state = _minuteOf(clock()));
    ref.onDispose(timer.cancel);
    return _minuteOf(clock());
  }

  DateTime _minuteOf(DateTime time) {
    final utc = time.toUtc();
    return DateTime.utc(utc.year, utc.month, utc.day, utc.hour, utc.minute);
  }
}
