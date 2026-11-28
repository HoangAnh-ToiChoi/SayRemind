import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/screens/alarm/helpers/snooze_message.dart';

void main() {
  test('ghi giờ nhắc lại dạng HH:mm', () {
    expect(
      snoozeMessage(DateTime.utc(2026, 11, 28, 7, 5)),
      'Sẽ nhắc lại lúc 07:05',
    );
  });
}
