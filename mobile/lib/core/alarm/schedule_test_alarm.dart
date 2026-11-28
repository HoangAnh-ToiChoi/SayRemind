// Nút "Thử kêu" ở màn Kiểm tra báo thức và trong Cài đặt.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'alarm_providers.dart';
import 'test_alarm_message.dart';

Future<void> scheduleTestAlarm(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final prefsStore = ref.read(alarmPrefsStoreProvider);
  final scheduler = ref.read(alarmSchedulerProvider);
  String message;
  try {
    await scheduler.scheduleTest();
    message = testAlarmMessage((await prefsStore.read()).style);
  } on Object catch (error) {
    debugPrint('Không đặt được chuông thử: ${error.runtimeType}');
    message = 'Không đặt được chuông thử. Kiểm tra các mục chưa bật.';
  }
  if (!messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
