import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/speech_cycle.dart';

void main() {
  Duration seconds(num value) => Duration(milliseconds: (value * 1000).round());

  test('mở màn ngay khi chuông kêu: đọc ở giây thứ 3, đủ số lần', () {
    final plan = speechPlan(Duration.zero);

    expect(plan.first, seconds(3));
    expect(plan.times, speakTimes);
    expect(speakEvery * speakTimes, const Duration(minutes: 5));
  });

  test('mở màn trễ: chờ tới nhịp kế tiếp để đọc đúng lúc chuông nhỏ', () {
    final plan = speechPlan(seconds(7));

    expect(plan.first, seconds(6));
    expect(plan.times, speakTimes - 1);
  });

  test('vừa lỡ nhịp chưa tới 1 giây thì đọc luôn', () {
    expect(speechPlan(seconds(3.8)).first, Duration.zero);
    expect(speechPlan(seconds(13.8)).times, speakTimes - 1);
    expect(speechPlan(seconds(4.5)).first, seconds(8.5));
  });

  test('chuông đã kêu quá lâu hoặc giờ máy lệch: chỉ đọc một lần', () {
    for (final since in [const Duration(minutes: 6), seconds(-30)]) {
      final plan = speechPlan(since);

      expect(plan.first, speakDelay, reason: '$since');
      expect(plan.times, 1, reason: '$since');
    }
  });

  test('chuông nhỏ đúng lúc máy đọc, ở mọi nhịp', () {
    final steps = ringSteps();
    for (var i = 0; i < speakTimes; i++) {
      final start = speakDelay + speakEvery * i;
      final low = steps.where((step) => step.ducked).map((step) => step.at);
      expect(low, containsAll([start, start + const Duration(seconds: 5)]));
    }
    // Gói nội suy giữa các mốc nên giờ phải tăng dần
    for (var i = 1; i < steps.length; i++) {
      expect(steps[i].at, greaterThan(steps[i - 1].at));
    }
    expect(steps.first.at, Duration.zero);
    expect(steps.last.ducked, isFalse);
  });
}
