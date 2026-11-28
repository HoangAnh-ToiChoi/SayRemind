import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/alarm_prefs.dart';
import 'package:sayremind/core/alarm/alarm_prefs_store.dart';

void main() {
  const custom = AlarmPrefs(
    sound: AlarmSound.custom(
      title: 'Rạng đông',
      path: '/data/app/alarm_sounds/sound_1',
      sourceUri: 'content://media/internal/audio/media/7',
    ),
    style: AlarmStyle.vibrateOnly,
  );

  test('mặc định: chuông của máy, chuông và rung', () {
    const prefs = AlarmPrefs();

    expect(prefs.sound.isSystem, isTrue);
    expect(prefs.style, AlarmStyle.ringAndVibrate);
  });

  test('lưu rồi đọc lại còn nguyên (mở lại app)', () async {
    FlutterSecureStorage.setMockInitialValues({});

    await const SecureAlarmPrefsStore().write(custom);

    expect(await const SecureAlarmPrefsStore().read(), custom);
  });

  for (final broken in ['không phải json', '[]', '{"style":"gì đó"}']) {
    test('bản lưu hỏng ($broken) thì dùng mặc định', () async {
      FlutterSecureStorage.setMockInitialValues({'alarm_prefs': broken});

      expect(await const SecureAlarmPrefsStore().read(), const AlarmPrefs());
    });
  }

  test('âm đã chọn thiếu đường dẫn thì coi như mặc định', () {
    final prefs = AlarmPrefs.fromJson({
      'style': 'ringOnly',
      'sound': {'title': 'x'},
    });

    expect(prefs.sound.isSystem, isTrue);
    expect(prefs.style, AlarmStyle.ringOnly);
  });

  test('kho máy lỗi khi đọc thì dùng mặc định', () async {
    expect(
      await SecureAlarmPrefsStore(_BrokenStorage()).read(),
      const AlarmPrefs(),
    );
  });
}

class _BrokenStorage extends FlutterSecureStorage {
  @override
  Future<String?> read({
    required String key,
    AndroidOptions? aOptions,
    AppleOptions? iOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw PlatformException(code: 'hỏng');
}
