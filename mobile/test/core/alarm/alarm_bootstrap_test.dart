import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/alarm_providers.dart';
import 'package:sayremind/core/alarm/scheduled_alarm.dart';

import '../../../preview/fake_alarm_gateway.dart';
import '../../../preview/fake_local_notifier.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  test('thông báo lỡ hẹn dùng dải mã riêng, không đụng mã báo thức', () async {
    final notifier = FakeLocalNotifier();
    final container = testContainer(
      service: FakeReminderService(),
      notifier: notifier,
      alarms: MemoryAlarmGateway([
        for (final id in [1, 2])
          ScheduledAlarm.forReminder(
            reminderAt('$id', const Duration(hours: -2)),
            id: id,
            at: testNow.subtract(const Duration(hours: 2)),
          ),
      ]),
    );

    container.read(alarmBootstrapProvider);
    await pumpEventQueue();

    expect(notifier.shownIds, [-1, -2]);
  });
}
