import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/alarm_prefs.dart';
import 'package:sayremind/core/alarm/alarm_prefs_provider.dart';
import 'package:sayremind/core/alarm/alarm_sound_device.dart';
import 'package:sayremind/core/alarm/scheduled_alarm.dart';

import '../../../preview/fake_alarm_gateway.dart';
import '../../../preview/fake_alarm_sound_device.dart';
import '../../../preview/memory_alarm_prefs_store.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

const picked = AlarmSound.custom(
  title: 'Gió',
  path: '/copies/new',
  sourceUri: 'content://2',
);

void main() {
  late MemoryAlarmGateway alarms;
  late FakeAlarmSoundDevice device;
  late MemoryAlarmPrefsStore store;
  late ProviderContainer container;

  AlarmPrefsNotifier notifier() => container.read(alarmPrefsProvider.notifier);

  setUp(() async {
    alarms = MemoryAlarmGateway([
      ScheduledAlarm.forReminder(
        reminderAt('a', const Duration(hours: 1)),
        id: 1,
        at: testNow.add(const Duration(hours: 1)),
      ),
    ])..soundsInUse.add('/copies/queued');
    device = FakeAlarmSoundDevice();
    store = MemoryAlarmPrefsStore();
    container = testContainer(
      service: FakeReminderService(),
      alarms: alarms,
      soundDevice: device,
      alarmPrefs: store,
    );
    await container.read(alarmPrefsProvider.future);
    alarms.calls.clear();
  });

  test('đổi kiểu báo: lưu và đặt lại báo thức đang chờ', () async {
    final outcome = await notifier().setStyle(AlarmStyle.vibrateOnly);

    expect(outcome, AlarmPrefsChange.saved);
    expect(store.value.style, AlarmStyle.vibrateOnly);
    expect(
      container.read(alarmPrefsProvider).value?.style,
      AlarmStyle.vibrateOnly,
    );
    expect(alarms.calls, ['set 1']);
  });

  test('chọn âm: lưu, đặt lại, chỉ giữ bản sao còn dùng', () async {
    device.next = () async => picked;

    final outcome = await notifier().chooseSound();

    expect(outcome, AlarmPrefsChange.saved);
    expect(store.value.sound, picked);
    expect(alarms.calls, ['set 1']);
    expect(device.kept, {'/copies/new', '/copies/queued'});
  });

  test('đóng bộ chọn thì không đổi gì', () async {
    device.next = () async => null;

    expect(await notifier().chooseSound(), AlarmPrefsChange.unchanged);
    expect(alarms.calls, isEmpty);
  });

  test('âm không đọc được thì về mặc định và đặt lại', () async {
    store.value = const AlarmPrefs(sound: picked);
    container.invalidate(alarmPrefsProvider);
    await container.read(alarmPrefsProvider.future);
    device.next = () async => throw const AlarmSoundException(unusable: true);

    expect(await notifier().chooseSound(), AlarmPrefsChange.usedDefault);
    expect(store.value.sound.isSystem, isTrue);
    expect(alarms.calls, ['set 1']);
  });

  test('không mở được bộ chọn thì giữ âm cũ', () async {
    store.value = const AlarmPrefs(sound: picked);
    container.invalidate(alarmPrefsProvider);
    await container.read(alarmPrefsProvider.future);
    device.next = () async => throw const AlarmSoundException(unusable: false);

    expect(await notifier().chooseSound(), AlarmPrefsChange.pickerFailed);
    expect(store.value.sound, picked);
    expect(alarms.calls, isEmpty);
  });

  test('ghi không được thì giữ cài đặt cũ', () async {
    store.failWrites = true;

    final outcome = await notifier().setStyle(AlarmStyle.ringOnly);

    expect(outcome, AlarmPrefsChange.saveFailed);
    expect(
      container.read(alarmPrefsProvider).value?.style,
      AlarmStyle.ringAndVibrate,
    );
    expect(alarms.calls, isEmpty);
  });

  test('đặt lại hỏng thì vẫn lưu nhưng báo rõ', () async {
    alarms.failReads = true;

    final outcome = await notifier().setStyle(AlarmStyle.ringOnly);

    expect(outcome, AlarmPrefsChange.rearmFailed);
    expect(store.value.style, AlarmStyle.ringOnly);
    expect(device.kept, isNull);
  });
}
