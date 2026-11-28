import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../clock/clock_providers.dart';
import '../format/date_labels.dart';
import '../local_db/local_db_providers.dart';
import '../notifications/notification_providers.dart';
import '../session/local_data_wiper.dart';
import '../timezone/device_timezone.dart';
import 'alarm_gateway.dart';
import 'alarm_package_gateway.dart';
import 'alarm_rules.dart';
import 'alarm_scheduler.dart';

final alarmGatewayProvider = Provider<AlarmGateway>(
  (ref) => AlarmPackageGateway(),
);

final alarmSchedulerProvider = Provider<AlarmScheduler>((ref) {
  final cache = ref.watch(reminderCacheProvider);
  return AlarmScheduler(
    gateway: ref.watch(alarmGatewayProvider),
    alarmIds: cache.alarmIds,
    timezone: ref.watch(timezoneProvider),
    clock: ref.watch(clockProvider),
  );
});

/// App theo dõi provider này một lần lúc mở: khởi động báo thức, báo lỡ hẹn.
final alarmBootstrapProvider = Provider<void>((ref) {
  final scheduler = ref.watch(alarmSchedulerProvider);
  final notifier = ref.watch(localNotifierProvider);
  final clock = ref.watch(wallClockProvider);
  final wiped = ref.read(startupWipeProvider.future);
  unawaited(() async {
    // Vừa xóa dữ liệu còn sót thì không được báo lỡ hẹn của người cũ
    if (await wiped) return;
    for (final alarm in await scheduler.start()) {
      final time = fullDateTimeLabel(clock.wallTimeOf(alarm.at));
      await notifier.show(
        id: missedNotificationId(alarm.id),
        title: 'Lỡ hẹn',
        body: 'Bạn đã lỡ: ${alarm.title} lúc $time',
      );
    }
  }());
});
