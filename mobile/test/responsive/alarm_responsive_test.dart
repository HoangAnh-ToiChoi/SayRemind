import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/scheduled_alarm.dart';
import 'package:sayremind/core/reminders/reminder.dart';
import 'package:sayremind/screens/alarm/providers/alarm_provider.dart';

import '../../preview/fake_alarm_gateway.dart';
import '../helpers/fake_reminder_service.dart';
import '../helpers/pump_app.dart';
import '../helpers/screen_sizes.dart';

const longTitle =
    'Đóng tiền điện, tiền nước và tiền mạng của phòng trọ trước khi bị cắt '
    'vào cuối tuần này, nhớ mang theo hóa đơn tháng trước';

void main() {
  final reminder = Reminder(
    id: 'a',
    title: longTitle,
    note: 'Mang theo hóa đơn tháng trước và tiền lẻ để đóng cho chủ nhà',
    remindAt: testNow,
  );

  testOnPhones('báo thức: thấy giờ, tiêu đề, hai nút không cần cuộn', (
    tester,
    size,
  ) async {
    final gateway = MemoryAlarmGateway([
      ScheduledAlarm.forReminder(reminder, id: 7, at: testNow),
    ])..ringing.add(7);
    final container = testContainer(
      service: FakeReminderService([reminder]),
      alarms: gateway,
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();

    expectFullyVisible(tester, find.text('12:00'));
    final title = find.text(longTitle);
    expectFullyVisible(tester, title);
    // Tiêu đề dài: đủ ít nhất 2 dòng rồi mới cắt bằng dấu "…"
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: title, matching: find.byType(RichText)),
    );
    expect(paragraph.maxLines, greaterThanOrEqualTo(2));
    expect(paragraph.overflow, TextOverflow.ellipsis);
    final lines = paragraph.getBoxesForSelection(
      const TextSelection(baseOffset: 0, extentOffset: longTitle.length),
    );
    expect(
      lines.map((box) => box.top.round()).toSet().length,
      greaterThanOrEqualTo(2),
    );
    // Khung chữ không bị ép thấp hơn số dòng nó vẽ
    expect(
      paragraph.size.height,
      greaterThanOrEqualTo(
        paragraph.getMaxIntrinsicHeight(paragraph.size.width) - 0.5,
      ),
    );
    for (final label in ['Xong', 'Hoãn 10 phút']) {
      expectFullyVisible(tester, find.text(label));
      expect(find.text(label).hitTestable(), findsOneWidget);
    }
    await tester.pump(speakDelay);
  });

  testOnPhones('chuông lạc: nút Tắt chuông thấy ngay', (tester, size) async {
    final container = testContainer(
      service: FakeReminderService(),
      alarms: MemoryAlarmGateway()..ringing.add(9),
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    goTo(tester, '/alarm/khong-co');
    await tester.pumpAndSettle();

    expectFullyVisible(tester, find.text('Tắt chuông'));
  });
}
