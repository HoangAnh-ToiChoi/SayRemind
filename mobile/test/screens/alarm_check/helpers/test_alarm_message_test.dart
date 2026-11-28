import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/alarm_prefs.dart';
import 'package:sayremind/screens/alarm_check/helpers/test_alarm_message.dart';

void main() {
  test('câu báo nói đúng máy sẽ kêu hay chỉ rung', () {
    expect(
      testAlarmMessage(AlarmStyle.ringAndVibrate),
      startsWith('Chuông sẽ kêu'),
    );
    expect(testAlarmMessage(AlarmStyle.ringOnly), startsWith('Chuông sẽ kêu'));
    expect(testAlarmMessage(AlarmStyle.vibrateOnly), startsWith('Máy sẽ rung'));
  });
}
