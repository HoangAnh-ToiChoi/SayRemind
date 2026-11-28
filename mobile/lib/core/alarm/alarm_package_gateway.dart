import 'package:alarm/alarm.dart';
import 'package:flutter/foundation.dart';

import '../notifications/status_bar_icon.dart';
import 'alarm_audio.dart';
import 'alarm_gateway.dart';
import 'scheduled_alarm.dart';

const _fallbackBody = 'Tới giờ. Chạm để mở.';
const _volume = 0.8;
const _ducked = 0.12;

// Chuông 3 giây, nhỏ lại cho máy đọc tiêu đề, rồi to trở lại. Gói `alarm`
// không có lệnh tạm dừng nên hạ tiếng bằng lịch âm lượng chạy ở phía máy
final _fadeSteps = [
  VolumeFadeStep(Duration.zero, 1),
  VolumeFadeStep(const Duration(milliseconds: 2800), 1),
  VolumeFadeStep(const Duration(seconds: 3), _ducked),
  VolumeFadeStep(const Duration(seconds: 9), _ducked),
  VolumeFadeStep(const Duration(milliseconds: 9500), 1),
];

class AlarmPackageGateway implements AlarmGateway {
  AlarmPackageGateway({required this._audio});

  final Future<AlarmAudio> Function() _audio;

  @override
  Future<List<ScheduledAlarm>> start() async {
    // Phải đọc trước init(): init() xóa các báo thức đã quá giờ
    final saved = await scheduled();
    await Alarm.init();
    return saved;
  }

  @override
  Future<List<ScheduledAlarm>> scheduled() async => [
    for (final settings in await Alarm.getAlarms()) ?_fromSettings(settings),
  ];

  @override
  Future<Set<int>> ringingIds() async => {
    for (final settings in Alarm.ringing.value.alarms) settings.id,
  };

  @override
  Future<void> set(ScheduledAlarm alarm) async {
    final settings = alarmSettingsFor(alarm, await _audio());
    final accepted = await Alarm.set(alarmSettings: settings);
    if (!accepted) throw StateError('Máy từ chối đặt báo thức ${alarm.id}');
  }

  @override
  Future<Set<String>> soundPaths() async => {
    for (final settings in await Alarm.getAlarms()) ?settings.assetAudioPath,
  };

  @override
  Future<void> stop(int id) async {
    await Alarm.stop(id);
  }

  @override
  Future<void> stopAll() => Alarm.stopAll();

  @override
  Stream<ScheduledAlarm> get onRing {
    var previous = <int>{};
    return Alarm.ringing.expand((ringing) {
      final fresh = [
        for (final settings in ringing.alarms)
          if (!previous.contains(settings.id)) ?_fromSettings(settings),
      ];
      previous = {for (final settings in ringing.alarms) settings.id};
      return fresh;
    });
  }

  ScheduledAlarm? _fromSettings(AlarmSettings settings) =>
      ScheduledAlarm.fromPayload(
        settings.payload,
        id: settings.id,
        at: settings.dateTime,
      );
}

@visibleForTesting
AlarmSettings alarmSettingsFor(
  ScheduledAlarm alarm, [
  AlarmAudio audio = const AlarmAudio(),
]) => AlarmSettings(
  id: alarm.id,
  // Gói lưu giờ bằng toIso8601String(): giờ địa phương không kèm độ lệch nên
  // đổi múi giờ sẽ bị đọc thành mốc khác. Giờ UTC thì giữ nguyên mốc
  dateTime: alarm.at.toUtc(),
  assetAudioPath: audio.soundPath,
  vibrate: audio.vibrate,
  payload: alarm.toPayload(),
  // Hai lịch trùng giờ: kêu lần lượt, không đè mất nhau
  allowSameSecondScheduling: true,
  // Vuốt app khỏi danh sách gần đây không được làm tắt chuông
  androidStopAlarmOnTermination: false,
  warningNotificationOnKill: false,
  // "Chỉ rung" không đặt âm lượng: gói sẽ để nguyên âm báo thức của máy
  volumeSettings: audio.silent
      ? const VolumeSettings.fixed()
      : VolumeSettings.staircaseFade(volume: _volume, fadeSteps: _fadeSteps),
  // Không có nút tắt trên thông báo: phải vào màn báo thức bấm Xong / Hoãn
  // thì lịch lặp mới được đặt lần kế tiếp
  notificationSettings: NotificationSettings(
    title: alarm.title,
    body: alarm.note ?? _fallbackBody,
    icon: statusBarIcon,
    androidStopAlarmOnDismiss: false,
  ),
);
