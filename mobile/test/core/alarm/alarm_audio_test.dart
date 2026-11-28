import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/alarm_audio.dart';
import 'package:sayremind/core/alarm/alarm_prefs.dart';

import '../../../preview/fake_alarm_sound_device.dart';

void main() {
  const picked = AlarmSound.custom(
    title: 'Rạng đông',
    path: '/data/app/alarm_sounds/sound_1',
    sourceUri: 'content://media/internal/audio/media/7',
  );
  late FakeAlarmSoundDevice device;

  setUp(() => device = FakeAlarmSoundDevice()..playable.add(picked.path!));

  Future<AlarmAudio> resolve({
    AlarmSound sound = const AlarmSound.system(),
    AlarmStyle style = AlarmStyle.ringAndVibrate,
  }) => resolveAlarmAudio(AlarmPrefs(sound: sound, style: style), device);

  test('mặc định: để gói phát chuông báo thức của máy, có rung', () async {
    final audio = await resolve();

    expect(audio.soundPath, isNull);
    expect(audio.vibrate, isTrue);
    expect(audio.silent, isFalse);
  });

  test('âm đã chọn: đưa đường dẫn bản sao cho gói', () async {
    final audio = await resolve(sound: picked);

    expect(audio.soundPath, picked.path);
  });

  test('chỉ chuông thì không rung', () async {
    final audio = await resolve(style: AlarmStyle.ringOnly);

    expect(audio.vibrate, isFalse);
    expect(audio.silent, isFalse);
  });

  test('chỉ rung: file im lặng, kể cả khi đã chọn âm', () async {
    final audio = await resolve(sound: picked, style: AlarmStyle.vibrateOnly);

    expect(audio.soundPath, silentSoundAsset);
    expect(audio.vibrate, isTrue);
    expect(audio.silent, isTrue);
  });

  test('bản sao mất hoặc hỏng thì về chuông mặc định của máy', () async {
    device.playable.clear();

    final audio = await resolve(sound: picked);

    expect(audio.soundPath, isNull);
    expect(audio.silent, isFalse);
  });

  test(
    'máy không có chuông mặc định phát được thì dùng chuông kèm app',
    () async {
      device.defaultPlayable = false;

      expect((await resolve()).soundPath, bundledSoundAsset);
    },
  );

  test('không hỏi được máy thì dùng chuông kèm app, không để im', () async {
    device.broken = true;

    expect((await resolve(sound: picked)).soundPath, bundledSoundAsset);
    expect((await resolve()).soundPath, bundledSoundAsset);
  });
}
