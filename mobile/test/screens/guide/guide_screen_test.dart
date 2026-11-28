import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/constants/routes.dart';
import 'package:sayremind/core/alarm/alarm_prefs.dart';
import 'package:sayremind/router.dart';
import 'package:sayremind/screens/guide/guide_screen.dart';
import 'package:sayremind/screens/reminders/reminders_screen.dart';

import '../../../preview/fake_alarm_gateway.dart';
import '../../../preview/fake_permissions.dart';
import '../../../preview/memory_alarm_prefs_store.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/screen_sizes.dart';

void main() {
  late MemoryGuideStore guide;
  late MemoryAlarmPrefsStore prefs;
  late MemoryAlarmGateway alarms;

  setUp(() {
    // Đã xong phần quyền, chưa xem cách dùng
    guide = MemoryGuideStore(seen: true, usageSeen: false);
    prefs = MemoryAlarmPrefsStore();
    alarms = MemoryAlarmGateway();
  });

  Future<void> open(WidgetTester tester) async {
    final container = testContainer(
      service: FakeReminderService([reminderAt('a', const Duration(hours: 1))]),
      guide: guide,
      alarmPrefs: prefs,
      alarms: alarms,
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('tự hiện khi chưa xem; ba trang rồi về trang chủ', (
    tester,
  ) async {
    await open(tester);

    expect(find.byType(GuideScreen), findsOneWidget);
    expect(find.text('Cách dùng · 1/3'), findsOneWidget);
    expect(find.text('Màn lịch của bạn'), findsOneWidget);
    expect(find.text('Bỏ qua'), findsOneWidget);
    await tap(tester, 'Tiếp theo');
    expect(find.text('Nói rồi chốt lịch'), findsOneWidget);
    expect(find.text('Bỏ qua'), findsOneWidget);
    await tap(tester, 'Tiếp theo');
    expect(find.text('Khi tới giờ'), findsOneWidget);
    expect(find.text('Bỏ qua'), findsNothing);
    expect(guide.usageSeen, isFalse);

    await tap(tester, 'Bắt đầu dùng');

    expect(guide.usageSeen, isTrue);
    expect(find.byType(RemindersScreen), findsOneWidget);
  });

  testWidgets('chữ không hứa nút xong cho lịch lặp', (tester) async {
    await open(tester);

    expect(
      find.textContaining('Việc một lần làm xong thì bấm', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('nút quay lại của máy lùi một trang', (tester) async {
    await open(tester);
    await tap(tester, 'Tiếp theo');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Cách dùng · 1/3'), findsOneWidget);
  });

  testWidgets('đã xem rồi thì không tự hiện', (tester) async {
    guide.usageSeen = true;

    await open(tester);

    expect(find.byType(GuideScreen), findsNothing);
  });

  testWidgets('chọn kiểu báo đổi cài đặt thật và đặt lại báo thức', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'Tiếp theo');
    await tap(tester, 'Tiếp theo');
    alarms.calls.clear();

    await tap(tester, 'Chỉ rung');

    expect(prefs.value.style, AlarmStyle.vibrateOnly);
    expect(alarms.calls.where((c) => c.startsWith('set ')), isNotEmpty);
    final chosen = tester.getSemantics(find.text('Chỉ rung'));
    expect(chosen.flagsCollection.isSelected.toBoolOrNull(), isTrue);
  });

  testWidgets('không lưu được kiểu báo thì báo, giữ lựa chọn cũ', (
    tester,
  ) async {
    prefs.failWrites = true;
    await open(tester);
    await tap(tester, 'Tiếp theo');
    await tap(tester, 'Tiếp theo');

    await tap(tester, 'Chỉ chuông');

    expect(find.text('Chưa lưu được cài đặt. Thử lại.'), findsOneWidget);
    expect(prefs.value.style, AlarmStyle.ringAndVibrate);
  });

  testOnPhones('ba trang: nút chính luôn dùng được, đọc được hết', (
    tester,
    size,
  ) async {
    final container = testContainer(
      service: FakeReminderService(),
      guide: MemoryGuideStore(seen: true),
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    unawaited(container.read(routerProvider).push(Routes.guide));
    await tester.pumpAndSettle();

    void usable(String label) {
      expectFullyVisible(tester, find.text(label));
      expect(find.text(label).hitTestable(), findsOneWidget);
    }

    Future<void> lastPoint(String text) =>
        expectReachable(tester, find.textContaining(text, findRichText: true));

    usable('Tiếp theo');
    usable('Bỏ qua');
    await lastPoint('không tiện nói');
    await tap(tester, 'Tiếp theo');
    usable('Tiếp theo');
    await lastPoint('Muốn đổi, xóa');
    await tap(tester, 'Tiếp theo');
    usable('Bắt đầu dùng');
    await lastPoint('một lần để chắc máy kêu được');
    for (final label in ['Chuông và rung', 'Chỉ chuông', 'Chỉ rung']) {
      await expectReachable(tester, find.text(label));
      expect(find.text(label).hitTestable(), findsOneWidget);
    }
    // Đo vùng chạm lúc cả hàng chip nằm trọn trong khung cuộn
    await Scrollable.ensureVisible(
      tester.element(find.text('Chỉ rung')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });
}
