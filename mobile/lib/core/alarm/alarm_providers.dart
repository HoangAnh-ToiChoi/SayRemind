import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../clock/clock_providers.dart';
import '../format/date_labels.dart';
import '../local_db/local_db_providers.dart';
import '../notifications/notification_providers.dart';
import '../session/local_data_wiper.dart';
import '../timezone/device_timezone.dart';
import 'alarm_audio.dart';
import 'alarm_gateway.dart';
import 'alarm_package_gateway.dart';
import 'alarm_prefs_store.dart';
import 'alarm_rules.dart';
import 'alarm_scheduler.dart';
import 'alarm_sound_device.dart';

final alarmPrefsStoreProvider = Provider<AlarmPrefsStore>(
  (ref) => const SecureAlarmPrefsStore(),
);

final alarmSoundDeviceProvider = Provider<AlarmSoundDevice>(
  (ref) => const ChannelAlarmSoundDevice(),
);

final alarmGatewayProvider = Provider<AlarmGateway>((ref) {
  final store = ref.watch(alarmPrefsStoreProvider);
  final device = ref.watch(alarmSoundDeviceProvider);
  // Đọc lại mỗi lần đặt: Hoãn và lần lặp kế tiếp cũng theo cài đặt mới nhất
  return AlarmPackageGateway(
    audio: () async => resolveAlarmAudio(await store.read(), device),
  );
});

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
