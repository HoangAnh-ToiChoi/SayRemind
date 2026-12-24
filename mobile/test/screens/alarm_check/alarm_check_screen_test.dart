import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/alarm_prefs.dart';
import 'package:sayremind/core/alarm/alarm_scheduler.dart';
import 'package:sayremind/screens/alarm/alarm_screen.dart';
import 'package:sayremind/screens/reminders/widgets/avatar_button.dart';

import '../../../preview/fake_alarm_gateway.dart';
import '../../../preview/fake_permissions.dart';
import '../../../preview/memory_alarm_prefs_store.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('5 mục trạng thái, bấm Bật thì chuyển sang đã bật', (
    tester,
  ) async {
    final container = testContainer(
      service: FakeReminderService(),
      permissions: FakePermissionGateway(),
    );
    await pumpApp(tester, container, small: true);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AvatarButton));
    await tester.pumpAndSettle();
    final all = find.text('Xem tất cả quyền (3 đã bật)');
    await tester.ensureVisible(all);
    await tester.pumpAndSettle();
    await tester.tap(all);
    await tester.pumpAndSettle();

    expect(find.textContaining('Còn 2 mục chưa bật'), findsOneWidget);
    expect(find.text('Micro'), findsOneWidget);

    final list = find.byType(ListView);
    for (var left = 2; left > 0; left--) {
      // Hai mục thiếu nằm cuối danh sách, màn nhỏ phải cuộn mới thấy
      for (var i = 0; i < 10 && find.text('Bật').evaluate().isEmpty; i++) {
        await tester.drag(list, const Offset(0, -120));
        await tester.pump();
      }
      await tester.ensureVisible(find.text('Bật').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bật').first);
      await tester.pumpAndSettle();
    }

    expect(find.text('Bật'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chỉ rung: nút thử báo là máy sẽ rung', (tester) async {
    final container = testContainer(
      service: FakeReminderService(),
      alarmPrefs: MemoryAlarmPrefsStore(
        const AlarmPrefs(style: AlarmStyle.vibrateOnly),
      ),
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    goTo(tester, '/settings/alarm-check');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thử kêu sau 10 giây'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Máy sẽ rung sau 10 giây'), findsOneWidget);
  });

  testWidgets('Thử kêu đặt chuông sau 10 giây, kêu thì mở màn báo thức', (
    tester,
  ) async {
    final alarms = MemoryAlarmGateway();
    final container = testContainer(
      service: FakeReminderService(),
      alarms: alarms,
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    goTo(tester, '/settings/alarm-check');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thử kêu sau 10 giây'));
    await tester.pumpAndSettle();

    expect(
      alarms.alarms[testAlarmId]?.at,
      testNow.add(const Duration(seconds: 10)),
    );
    expect(find.textContaining('Chuông sẽ kêu sau 10 giây'), findsOneWidget);

    // Đồng hồ test đứng yên nên cho chuông kêu bằng tay
    alarms.ring(testAlarmId);
    await tester.pumpAndSettle();

    expect(find.byType(AlarmScreen), findsOneWidget);
    expect(find.text('Thử báo thức'), findsOneWidget);
    // Cho hẹn giờ đọc to chạy xong
    await tester.pump(const Duration(seconds: 3));
    await closeScreen(tester);
  });
}
