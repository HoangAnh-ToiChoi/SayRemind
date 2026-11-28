import 'dart:convert';

import 'package:alarm/alarm.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/alarm_package_gateway.dart';
import 'package:sayremind/core/alarm/scheduled_alarm.dart';

import '../../helpers/fake_reminder_service.dart';

void main() {
  test('giờ gói lưu lại mang múi giờ, đổi múi giờ máy không bị lệch', () {
    final settings = alarmSettingsFor(
      ScheduledAlarm.forReminder(
        reminderAt('a', const Duration(hours: 1)),
        id: 1,
        at: testNow.add(const Duration(hours: 1)),
      ),
    );

    final saved = jsonEncode(settings.toJson());

    // Chuỗi giờ không có "Z" sẽ bị đọc theo múi giờ lúc đọc
    expect(saved, contains('"dateTime":"2026-11-28T06:00:00.000Z"'));
    final read = AlarmSettings.fromJson(
      jsonDecode(saved) as Map<String, dynamic>,
    );
    expect(read.dateTime, testNow.add(const Duration(hours: 1)));
  });
}
