import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/constants/routes.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/router.dart';
import 'package:sayremind/core/reminders/form/validate_reminder.dart';
import 'package:sayremind/screens/reminder_form/reminder_form_screen.dart';
import 'package:sayremind/services/api_exception.dart';

import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

import 'package:sayremind/theme/app_icons.dart';

const title = Key('titleField');

void main() {
  final missed = reminderAt(
    'lo',
    const Duration(hours: -2),
    title: 'Gửi hồ sơ',
  );
  late FakeReminderService service;

  setUp(() => service = FakeReminderService([missed]));

  Future<void> open(
    WidgetTester tester,
    String route, {
    bool small = false,
  }) async {
    final container = testContainer(service: service);
    await pumpApp(tester, container, small: small);
    await tester.pumpAndSettle();
    unawaited(container.read(routerProvider).push(route));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Lưu lịch'));
    await tester.pumpAndSettle();
  }

  testWidgets('tạo: mặc định giờ tròn kế tiếp, lưu thì về danh sách', (
    tester,
  ) async {
    await open(tester, Routes.reminderNew);

    expect(find.text('28/11/2026'), findsOneWidget);
    expect(find.text('13:00'), findsOneWidget);
    expect(find.text('Xóa lịch'), findsNothing);

    await tester.enterText(find.byKey(title), '  Gọi cho mẹ ');
    await tester.ensureVisible(find.text('Hằng tuần'));
    await tester.tap(find.text('Hằng tuần'));
    await save(tester);

    final draft = service.created.single;
    expect(draft.title, 'Gọi cho mẹ');
    expect(draft.note, isNull);
    expect(draft.repeat, Repeat.weekly);
    // 13:00 giờ Việt Nam
    expect(draft.remindAt, DateTime.utc(2026, 11, 28, 6));
    expect(find.byType(ReminderFormScreen), findsNothing);
    expect(find.text('Gọi cho mẹ'), findsWidgets);
  });

  testWidgets('tiêu đề trống thì báo tại ô, không gọi server', (tester) async {
    await open(tester, Routes.reminderNew);

    await save(tester);

    expect(find.text(emptyTitleError), findsOneWidget);
    expect(service.created, isEmpty);

    await tester.enterText(find.byKey(title), 'a');
    await tester.pump();
    expect(find.text(emptyTitleError), findsNothing);
  });

  testWidgets('chọn giờ đã qua thì báo lỗi ngay tại ô giờ', (tester) async {
    await open(tester, Routes.reminderNew);
    await tester.enterText(find.byKey(title), 'Họp');

    await tester.tap(find.text('13:00'));
    await tester.pumpAndSettle();
    // Bộ chọn giờ ở chế độ nhập số
    await tester.tap(find.byIcon(AppIcons.keyboard));
    await tester.pumpAndSettle();
    final inputs = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(inputs.first, '08');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('08:00'), findsOneWidget);

    await save(tester);

    expect(find.text(pastTimeError), findsOneWidget);
    expect(service.created, isEmpty);
  });

  testWidgets('bộ chọn ngày tiếng Việt', (tester) async {
    await open(tester, Routes.reminderNew);

    await tester.tap(find.text('28/11/2026'));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(find.text('Huỷ'), findsOneWidget);
  });

  testWidgets('đang lưu thì khóa nút và không rời màn được', (tester) async {
    await open(tester, Routes.reminderNew);
    final gate = Completer<void>();
    service.gate = gate.future;
    await tester.enterText(find.byKey(title), 'Họp');

    await tester.tap(find.text('Lưu lịch'));
    await tester.pump();

    expect(find.text('Đang lưu…'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton).last).onPressed,
      isNull,
    );
    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pump();
    expect(find.byType(ReminderFormScreen), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();
    expect(service.created, hasLength(1));
    expect(find.byType(ReminderFormScreen), findsNothing);
  });

  testWidgets('lỗi mạng: giữ dữ liệu, thử lại thì lưu được', (tester) async {
    await open(tester, Routes.reminderNew);
    service.failure = ApiException.network;
    await tester.enterText(find.byKey(title), 'Họp lớp');

    await save(tester);

    expect(find.text(ApiException.network.message), findsOneWidget);
    expect(find.text('Họp lớp'), findsOneWidget);

    service.failure = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(service.created.single.title, 'Họp lớp');
    expect(find.byType(ReminderFormScreen), findsNothing);
  });

  testWidgets('sửa nội dung lịch đã lỡ chỉ gửi trường đã đổi', (tester) async {
    await open(tester, Routes.reminderEdit('lo'));
    expect(find.text('10:00'), findsOneWidget);

    await tester.enterText(find.byKey(title), 'Gửi hồ sơ xin việc');
    await save(tester);

    expect(service.changes, [
      {'title': 'Gửi hồ sơ xin việc'},
    ]);
    expect(find.byType(ReminderFormScreen), findsNothing);
  });

  testWidgets('không đổi gì thì đóng form, không gọi server', (tester) async {
    await open(tester, Routes.reminderEdit('lo'));

    await save(tester);

    expect(service.calls, ['list']);
    expect(find.byType(ReminderFormScreen), findsNothing);
  });

  testWidgets('nút Xóa lịch trong form sửa có hỏi lại', (tester) async {
    await open(tester, Routes.reminderEdit('lo'));

    await tester.ensureVisible(find.text('Xóa lịch'));
    await tester.tap(find.text('Xóa lịch'));
    await tester.pumpAndSettle();
    expect(find.text('Xóa lịch này?'), findsOneWidget);
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();

    expect(service.calls, contains('delete lo'));
    expect(find.byType(ReminderFormScreen), findsNothing);
  });

  testWidgets('id không tồn tại', (tester) async {
    await open(tester, Routes.reminderEdit('khong-co'));

    expect(find.textContaining('Không tìm thấy lịch này'), findsOneWidget);
  });

  testWidgets('360x640, cỡ chữ 1.3: không tràn kể cả khi có lỗi', (
    tester,
  ) async {
    await open(tester, Routes.reminderEdit('lo'), small: true);
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

    service.failure = ApiException.network;
    await tester.enterText(find.byKey(title), 'x');
    await save(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Thử lại'), findsOneWidget);
  });
}
