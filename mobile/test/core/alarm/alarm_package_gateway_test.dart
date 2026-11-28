import 'dart:convert';
import 'dart:io';

import 'package:alarm/alarm.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/alarm_audio.dart';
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

  final alarm = testAlarmAt(testNow);

  test('mặc định: không đưa file, gói phát chuông báo thức của máy', () {
    final settings = alarmSettingsFor(alarm);

    expect(settings.assetAudioPath, isNull);
    expect(settings.vibrate, isTrue);
    expect(settings.volumeSettings.volume, 0.8);
    expect(settings.volumeSettings.fadeSteps, isNotEmpty);
  });

  test('chỉ chuông: không rung, vẫn nhỏ chuông cho máy đọc', () {
    final settings = alarmSettingsFor(
      alarm,
      const AlarmAudio(soundPath: '/copies/a', vibrate: false),
    );

    expect(settings.assetAudioPath, '/copies/a');
    expect(settings.vibrate, isFalse);
    expect(settings.volumeSettings.fadeSteps, isNotEmpty);
  });

  test('chỉ rung: file im lặng và không đụng âm lượng của máy', () {
    final settings = alarmSettingsFor(alarm, AlarmAudio.vibrateOnly);

    expect(settings.assetAudioPath, silentSoundAsset);
    expect(settings.vibrate, isTrue);
    expect(settings.loopAudio, isTrue);
    expect(settings.volumeSettings.volume, isNull);
    expect(settings.volumeSettings.volumeEnforced, isFalse);
    expect(settings.volumeSettings.fadeSteps, isEmpty);
  });

  test('file im lặng toàn mẫu bằng 0', () {
    final bytes = File(silentSoundAsset).readAsBytesSync();

    expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
    expect(bytes.length, greaterThan(44));
    expect(bytes.sublist(44).every((byte) => byte == 0), isTrue);
    expect(File('pubspec.yaml').readAsStringSync(), contains(silentSoundAsset));
  });
}

ScheduledAlarm testAlarmAt(DateTime at) =>
    ScheduledAlarm.forReminder(reminderAt('a', Duration.zero), id: 1, at: at);
