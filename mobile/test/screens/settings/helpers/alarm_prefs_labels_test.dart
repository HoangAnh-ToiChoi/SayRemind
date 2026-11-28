import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/alarm_prefs.dart';
import 'package:sayremind/core/alarm/alarm_prefs_provider.dart';
import 'package:sayremind/screens/settings/helpers/alarm_prefs_labels.dart';

void main() {
  const custom = AlarmSound.custom(title: 'Gió', path: '/p', sourceUri: 'u');

  test('tên âm báo trên dòng cài đặt', () {
    expect(soundLabel(const AlarmPrefs()), 'Mặc định của máy');
    expect(soundLabel(const AlarmPrefs(sound: custom)), 'Gió');
    expect(
      soundLabel(
        const AlarmPrefs(sound: custom, style: AlarmStyle.vibrateOnly),
      ),
      'Gió · không phát khi chỉ rung',
    );
  });

  test('tên ba kiểu báo', () {
    expect(AlarmStyle.values.map(styleLabel), [
      'Chuông và rung',
      'Chỉ chuông',
      'Chỉ rung',
    ]);
  });

  test('chỉ báo khi người dùng cần biết', () {
    expect(prefsChangeMessage(AlarmPrefsChange.saved), isNull);
    expect(prefsChangeMessage(AlarmPrefsChange.unchanged), isNull);
    for (final outcome in [
      AlarmPrefsChange.usedDefault,
      AlarmPrefsChange.pickerFailed,
      AlarmPrefsChange.saveFailed,
      AlarmPrefsChange.rearmFailed,
    ]) {
      expect(prefsChangeMessage(outcome), isNotEmpty, reason: outcome.name);
    }
  });
}
