import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/screens/reminders/helpers/countdown_label.dart';

void main() {
  final cases = {
    const Duration(seconds: 30): 'còn dưới 1 phút',
    const Duration(minutes: 1): 'còn 1 phút',
    const Duration(minutes: 4, seconds: 1): 'còn 5 phút',
    const Duration(hours: 2): 'còn 2 giờ',
    const Duration(hours: 2, minutes: 15): 'còn 2 giờ 15 phút',
    const Duration(hours: 36): 'còn 1 ngày',
    const Duration(days: 5): 'còn 5 ngày',
  };

  for (final entry in cases.entries) {
    test('${entry.key} là "${entry.value}"', () {
      expect(countdownLabel(entry.key), entry.value);
    });
  }
}
