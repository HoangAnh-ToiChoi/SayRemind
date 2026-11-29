import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/screens/voice/widgets/multi_confirm_sheet.dart';
import 'package:sayremind/screens/voice/widgets/slot_row.dart';
import 'package:sayremind/services/ai_service.dart';
import 'package:sayremind/services/api_exception.dart';
import 'package:sayremind/theme/app_icons.dart';

import '../../../preview/fake_alarm_gateway.dart';
import '../../../preview/fake_speech_input.dart';
import '../../helpers/fake_ai_service.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

Map<String, Object?> _item(String at) => {
  'title': 'Đi học',
  'remind_at': at,
  'repeat': 'weekly',
};

final _proposal = AiProposal(
  action: 'create_many',
  payload: {
    'items': [
      _item('2026-12-02T07:00:00+07:00'),
      _item('2026-12-05T11:00:00+07:00'),
    ],
  },
);

void main() {
  late FakeReminderService service;
  late FakeSpeechInput speech;
  late FakeAiService ai;
  late MemoryAlarmGateway alarms;

  setUp(() {
    service = FakeReminderService();
    speech = FakeSpeechInput();
    ai = FakeAiService(_proposal);
    alarms = MemoryAlarmGateway();
  });

  Future<ProviderContainer> open(
    WidgetTester tester, {
    bool small = false,
  }) async {
    final container = testContainer(
      service: service,
      speech: speech,
      ai: ai,
      alarms: alarms,
    );
    await pumpApp(tester, container, small: small);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nhấn để nói'));
    await tester.pumpAndSettle();
    speech.say('đi học thứ tư 7 giờ, thứ bảy 11 giờ');
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('hiện mỗi thứ một dòng; chưa bấm thì chưa lưu gì', (
    tester,
  ) async {
    await open(tester, small: true);

    expect(find.byType(MultiConfirmSheet), findsOneWidget);
    expect(find.byType(SlotRow), findsNWidgets(2));
    expect(find.text('Thứ Tư'), findsOneWidget);
    expect(find.text('Thứ Bảy'), findsOneWidget);
    expect(find.text('07:00'), findsOneWidget);
    expect(find.text('11:00'), findsOneWidget);
    expect(find.text('Lưu 2 lịch'), findsOneWidget);
    expect(service.calls, isNot(contains('createMany')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('lưu cả bộ bằng một lần gọi, đặt báo thức cho từng lịch', (
    tester,
  ) async {
    await open(tester);

    await tap(tester, find.text('Lưu 2 lịch'));

    expect(service.calls.where((c) => c == 'createMany'), hasLength(1));
    expect(service.calls, isNot(contains('create')));
    expect(service.created.map((d) => d.title), ['Đi học', 'Đi học']);
    expect(service.created.map((d) => d.repeat).toSet(), {Repeat.weekly});
    expect(alarms.alarms, hasLength(2));
    expect(find.text('Đã lưu 2 lịch.'), findsOneWidget);
  });

  testWidgets('bỏ chọn một dòng, bật lại được; chỉ lưu dòng đang chọn', (
    tester,
  ) async {
    await open(tester);

    await tap(tester, find.text('Thứ Tư'));
    expect(find.text('Lưu 1 lịch'), findsOneWidget);
    await tap(tester, find.text('Thứ Tư'));
    expect(find.text('Lưu 2 lịch'), findsOneWidget);
    await tap(tester, find.text('Thứ Bảy'));
    await tap(tester, find.text('Lưu 1 lịch'));

    expect(service.created, hasLength(1));
    // Chỉ còn dòng thứ Tư: 07:00 ngày 02/12 giờ Việt Nam
    expect(service.created.single.remindAt, DateTime.utc(2026, 12, 2));
  });

  testWidgets('bỏ hết thì không bấm lưu được', (tester) async {
    await open(tester);

    await tap(tester, find.text('Thứ Tư'));
    await tap(tester, find.text('Thứ Bảy'));
    await tap(tester, find.text('Lưu lịch'));

    expect(service.calls, isNot(contains('createMany')));
    expect(find.byType(MultiConfirmSheet), findsOneWidget);
  });

  testWidgets('đổi giờ một dòng bằng bộ chọn giờ, dòng kia giữ nguyên', (
    tester,
  ) async {
    await open(tester);

    await tap(tester, find.text('07:00'));
    await tester.tap(find.byIcon(AppIcons.keyboard));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.first, '8');
    await tester.enterText(fields.last, '30');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('08:30'), findsOneWidget);
    expect(find.text('11:00'), findsOneWidget);
    await tap(tester, find.text('Lưu 2 lịch'));
    // 08:30 thứ Tư 02/12 giờ Việt Nam
    expect(service.created.first.remindAt, DateTime.utc(2026, 12, 2, 1, 30));
    expect(service.created.last.remindAt, DateTime.utc(2026, 12, 5, 4));
  });

  testWidgets('sửa tên thì áp cho cả bộ; tên trống thì không lưu', (
    tester,
  ) async {
    await open(tester);
    final field = find.byKey(const Key('titleField'));

    await tester.enterText(field, '  ');
    await tap(tester, find.text('Lưu 2 lịch'));
    expect(service.calls, isNot(contains('createMany')));
    expect(find.text('Nhập nội dung lịch.'), findsOneWidget);

    await tester.enterText(field, 'Học thêm');
    await tap(tester, find.text('Lưu 2 lịch'));
    expect(service.created.map((d) => d.title).toSet(), {'Học thêm'});
  });

  testWidgets('lỗi mạng: giữ thẻ, báo lỗi, bấm lại thì lưu được', (
    tester,
  ) async {
    await open(tester);
    service.failure = ApiException.network;

    await tap(tester, find.text('Lưu 2 lịch'));

    expect(find.byType(MultiConfirmSheet), findsOneWidget);
    expect(find.text(ApiException.network.message), findsOneWidget);
    expect(alarms.alarms, isEmpty);

    service.failure = null;
    await tap(tester, find.text('Lưu 2 lịch'));
    expect(alarms.alarms, hasLength(2));
  });

  testWidgets('đề xuất sai dạng thì không hiện thẻ lưu', (tester) async {
    ai.proposal = const AiProposal(
      action: 'create_many',
      payload: {'items': <Object>[]},
    );

    await open(tester);

    expect(find.byType(MultiConfirmSheet), findsNothing);
    expect(service.calls, isNot(contains('createMany')));
  });
}
