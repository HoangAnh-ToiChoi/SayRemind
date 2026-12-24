import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/scheduled_alarm.dart';

import '../../../preview/fake_alarm_gateway.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  late DateTime now;

  /// Mở màn báo thức của chuông hẹn lúc 12:00, còn đồng hồ máy chỉ [at].
  Future<void> open(
    WidgetTester tester,
    DateTime at, {
    bool snoozed = false,
  }) async {
    now = at;
    final reminder = reminderAt('a', Duration.zero, title: 'Uống thuốc');
    final alarm = ScheduledAlarm.forReminder(
      reminder,
      id: 7,
      at: testNow,
      snoozed: snoozed,
    );
    final container = testContainer(
      service: FakeReminderService([reminder]),
      alarms: MemoryAlarmGateway([alarm])..ringing.add(7),
      clock: () => now,
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
  }

  testWidgets('mở màn muộn 3 phút thì hiện giờ thực, không phải giờ hẹn', (
    tester,
  ) async {
    await open(tester, testNow.add(const Duration(minutes: 3)));

    expect(find.text('12:03'), findsOneWidget);
    expect(find.text('12:00'), findsNothing);
    await closeScreen(tester);
  });

  testWidgets('kêu lại sau khi Hoãn: sang phút mới thì giờ chạy theo', (
    tester,
  ) async {
    // Hoãn cộng 10 phút từ lúc bấm nên thường kêu lại giữa phút
    await open(tester, testNow.add(const Duration(seconds: 50)), snoozed: true);
    expect(find.text('12:00'), findsOneWidget);

    now = testNow.add(const Duration(minutes: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('12:01'), findsOneWidget);
    await closeScreen(tester);
  });
}
