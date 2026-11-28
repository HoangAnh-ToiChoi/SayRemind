import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/scheduled_alarm.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/core/reminders/reminder.dart';
import 'package:sayremind/screens/alarm/alarm_screen.dart';
import 'package:sayremind/screens/alarm/providers/alarm_provider.dart';
import 'package:sayremind/screens/reminders/reminders_screen.dart';

import '../../../preview/fake_alarm_gateway.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  final first = reminderAt('a', Duration.zero, title: 'Uống thuốc');
  final second = reminderAt('b', Duration.zero, title: 'Họp nhóm');
  final daily = reminderAt(
    'a',
    Duration.zero,
    title: 'Uống thuốc',
    repeat: Repeat.daily,
  );

  ScheduledAlarm alarmOf(Reminder reminder, int id) =>
      ScheduledAlarm.forReminder(reminder, id: id, at: testNow);

  Future<void> open(
    WidgetTester tester,
    MemoryAlarmGateway gateway,
    Reminder reminder,
  ) async {
    final container = testContainer(
      service: FakeReminderService([reminder]),
      alarms: gateway,
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
  }

  for (final button in ['Xong', 'Hoãn 10 phút']) {
    testWidgets('$button xong còn chuông khác thì mở chuông đó', (
      tester,
    ) async {
      final gateway = MemoryAlarmGateway([alarmOf(first, 7)])..ringing.add(7);
      await open(tester, gateway, first);
      // Chuông sau bắt đầu kêu mà màn cũ chưa kịp được thay
      gateway.alarms[8] = alarmOf(second, 8);
      gateway.ringing.add(8);

      await tester.tap(find.text(button));
      await tester.pumpAndSettle();

      expect(find.byType(AlarmScreen), findsOneWidget);
      expect(find.text('Họp nhóm'), findsOneWidget);
      // Chuông mới đang chờ tới giờ đọc
      await tester.pump(speakDelay);
    });
  }

  testWidgets('Hoãn xong báo giờ sẽ nhắc lại', (tester) async {
    final gateway = MemoryAlarmGateway([alarmOf(first, 7)])..ringing.add(7);
    await open(tester, gateway, first);

    await tester.tap(find.text('Hoãn 10 phút'));
    await tester.pumpAndSettle();

    expect(find.byType(RemindersScreen), findsOneWidget);
    expect(find.text('Sẽ nhắc lại lúc 12:10'), findsOneWidget);
  });

  testWidgets('chuông kêu mà không tìm được lịch: có nút Tắt chuông', (
    tester,
  ) async {
    // Báo thức 9 đang kêu nhưng không đọc ra được lịch của nó
    final gateway = MemoryAlarmGateway()..ringing.add(9);
    await open(tester, gateway, first);

    goTo(tester, '/alarm/khong-co');
    await tester.pumpAndSettle();
    expect(find.byType(AlarmScreen), findsOneWidget);

    await tester.tap(find.text('Tắt chuông'));
    await tester.pumpAndSettle();

    expect(gateway.ringing, isEmpty);
    expect(find.byType(RemindersScreen), findsOneWidget);
  });

  testWidgets('đọc báo thức bị lỗi lúc đang kêu: vẫn tắt được', (tester) async {
    final gateway = _UnreadableGateway()..ringing.add(9);
    await open(tester, gateway, first);

    goTo(tester, '/alarm/a');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tắt chuông'));
    await tester.pumpAndSettle();

    expect(gateway.ringing, isEmpty);
    expect(find.byType(RemindersScreen), findsOneWidget);
  });

  for (final (button, reminder) in [('Hoãn 10 phút', first), ('Xong', daily)]) {
    testWidgets('$button: đặt lại hỏng thì vẫn rời được màn và báo rõ', (
      tester,
    ) async {
      final gateway = _RejectingGateway([alarmOf(reminder, 7)])..ringing.add(7);
      await open(tester, gateway, reminder);

      await tester.tap(find.text(button));
      await tester.pumpAndSettle();

      expect(gateway.ringing, isEmpty);
      expect(find.byType(AlarmScreen), findsNothing);
      expect(find.textContaining('chưa đặt được lần nhắc sau'), findsOneWidget);
      expect(find.textContaining('Sẽ nhắc lại lúc'), findsNothing);
    });
  }
}

class _RejectingGateway extends MemoryAlarmGateway {
  _RejectingGateway(super.saved);

  @override
  Future<void> set(ScheduledAlarm alarm) async => throw StateError('từ chối');
}

class _UnreadableGateway extends MemoryAlarmGateway {
  @override
  Future<List<ScheduledAlarm>> scheduled() async =>
      throw const FormatException('hỏng');
}
