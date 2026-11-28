import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/constants/routes.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/permissions/app_permission.dart';
import 'package:sayremind/core/reminders/form/validate_reminder.dart';
import 'package:sayremind/core/speech/speech_input.dart';
import 'package:sayremind/router.dart';
import 'package:sayremind/screens/login/login_screen.dart';
import 'package:sayremind/screens/reminder_form/reminder_form_screen.dart';
import 'package:sayremind/screens/voice/helpers/voice_card.dart';
import 'package:sayremind/screens/voice/voice_screen.dart';
import 'package:sayremind/screens/voice/widgets/diff_table.dart';
import 'package:sayremind/services/api_exception.dart';

import '../../../preview/fake_alarm_gateway.dart';
import '../../../preview/fake_permissions.dart';
import '../../../preview/fake_speaker.dart';
import '../../../preview/fake_speech_input.dart';
import '../../helpers/fake_ai_service.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

const title = Key('titleField');

void main() {
  final saved = reminderAt('a', const Duration(days: 1), title: 'Đi nha sĩ');
  late FakeReminderService service;
  late FakeSpeechInput speech;
  late FakeAiService ai;
  late FakeSpeaker speaker;
  late MemoryAlarmGateway alarms;

  setUp(() {
    service = FakeReminderService([saved]);
    speech = FakeSpeechInput();
    ai = FakeAiService();
    speaker = FakeSpeaker();
    alarms = MemoryAlarmGateway();
  });

  Future<void> open(
    WidgetTester tester, {
    FakePermissionGateway? gateway,
  }) async {
    final container = testContainer(
      service: service,
      speech: speech,
      ai: ai,
      speaker: speaker,
      alarms: alarms,
      permissions: gateway,
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nhấn và nói'));
    await tester.pumpAndSettle();
  }

  Future<void> say(WidgetTester tester, [String text = 'mai đi']) async {
    speech.say(text);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  Iterable<String> writes() => service.calls.where((call) => call != 'list');

  testWidgets('đang nghe: chữ hiện dần, bấm Xong thì gửi', (tester) async {
    await open(tester);

    expect(find.text('Đang nghe…'), findsOneWidget);
    speech.emit(const SpeechWords('mai đi nha'));
    await tester.pump();
    expect(find.text('mai đi nha'), findsOneWidget);

    await tap(tester, 'Xong');

    expect(ai.sent.single.$1, 'mai đi nha');
  });

  testWidgets('đang hiểu: hiện câu đã nói, đóng được và bỏ kết quả', (
    tester,
  ) async {
    final gate = Completer<void>();
    ai
      ..proposal = createProposal
      ..gate = gate.future;
    await open(tester);

    speech.say('mai đi nha sĩ');
    await tester.pump();
    expect(find.textContaining('Đang hiểu'), findsOneWidget);
    expect(find.textContaining('mai đi nha sĩ'), findsOneWidget);

    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    gate.complete();
    await tester.pumpAndSettle();

    expect(find.byType(VoiceScreen), findsNothing);
    expect(writes(), isEmpty);
  });

  testWidgets('thẻ tạo: sửa từng ô rồi bấm mới lưu, đặt lại báo thức', (
    tester,
  ) async {
    ai.proposal = createProposal;
    await open(tester);
    await say(tester, 'chiều mai 3 giờ đi nha sĩ');

    expect(find.text('Tạo lịch mới?'), findsOneWidget);
    expect(find.text('Bạn nói: "chiều mai 3 giờ đi nha sĩ"'), findsOneWidget);
    expect(find.text('29/11/2026'), findsOneWidget);
    expect(find.text('15:00'), findsOneWidget);
    expect(writes(), isEmpty);

    await tester.enterText(find.byKey(title), 'Khám răng');
    await tester.ensureVisible(find.text('Hằng tuần'));
    await tester.pumpAndSettle();
    await tap(tester, 'Hằng tuần');
    await tap(tester, 'Lưu lịch');

    expect(service.created.single.title, 'Khám răng');
    expect(service.created.single.repeat.name, 'weekly');
    expect(find.byType(VoiceScreen), findsNothing);
    expect(find.text('Đã lưu lịch.'), findsOneWidget);
    expect(alarms.alarms.values.map((a) => a.title), contains('Khám răng'));
  });

  testWidgets('bấm Lưu hai lần liền chỉ tạo một lịch', (tester) async {
    final gate = Completer<void>();
    ai.proposal = createProposal;
    await open(tester);
    await say(tester);
    service.gate = gate.future;

    await tester.tap(find.text('Lưu lịch'));
    await tester.pump();
    expect(find.text('Đang lưu…'), findsOneWidget);
    await tester.tap(find.text('Đang lưu…'), warnIfMissed: false);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(VoiceScreen), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();

    expect(service.created, hasLength(1));
  });

  testWidgets('Hủy thẻ: không lưu gì', (tester) async {
    ai.proposal = createProposal;
    await open(tester);
    await say(tester);

    await tap(tester, 'Hủy');

    expect(find.byType(VoiceScreen), findsNothing);
    expect(writes(), isEmpty);
  });

  testWidgets('lưu mất mạng: thẻ còn nguyên, thử lại được', (tester) async {
    ai.proposal = createProposal;
    await open(tester);
    await say(tester);
    service.failure = ApiException.network;

    await tap(tester, 'Lưu lịch');

    expect(find.text(ApiException.network.message), findsOneWidget);
    expect(find.text('Đi nha sĩ'), findsWidgets);
    service.failure = null;
    await tester.ensureVisible(find.text('Thử lại'));
    await tester.pumpAndSettle();
    await tap(tester, 'Thử lại');
    expect(service.created, hasLength(1));
    expect(find.byType(VoiceScreen), findsNothing);
  });

  testWidgets('giờ đã qua: cảnh báo, chưa cho lưu tới khi sửa', (tester) async {
    ai.proposal = pastProposal;
    await open(tester);
    await say(tester);

    expect(find.text(pastTimeError), findsOneWidget);
    final save = find.widgetWithText(FilledButton, 'Lưu lịch');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    // Đổi sang lặp hằng ngày thì giờ đã qua không còn là lỗi
    await tester.ensureVisible(find.text('Hằng ngày'));
    await tester.pumpAndSettle();
    await tap(tester, 'Hằng ngày');

    expect(find.text(pastTimeError), findsNothing);
    expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
  });

  testWidgets('thẻ sửa: bảng cũ và mới, bấm mới gửi', (tester) async {
    ai.proposal = updateProposal('a');
    await open(tester);
    await say(tester);

    expect(find.text('Sửa lịch này?'), findsOneWidget);
    final table = find.byType(DiffTable);
    for (final text in ['Hiện tại', 'Sau khi sửa', '29/11/2026', '12:00']) {
      expect(
        find.descendant(of: table, matching: find.text(text)),
        findsOneWidget,
        reason: text,
      );
    }
    expect(find.text('30/11/2026'), findsOneWidget);
    expect(find.text('16:00'), findsOneWidget);
    expect(find.byKey(title), findsNothing);
    expect(writes(), isEmpty);

    await tap(tester, 'Lưu thay đổi');

    expect(writes(), ['update a']);
    expect(service.changes.single.keys, ['remind_at']);
    expect(find.byType(VoiceScreen), findsNothing);
  });

  testWidgets('thẻ sửa với giờ đã qua: có ô chọn lại giờ, nút bị khóa', (
    tester,
  ) async {
    ai.proposal = updateProposal('a', {
      'remind_at': '2026-11-28T09:00:00+07:00',
    });
    await open(tester);
    await say(tester);

    expect(find.text(pastTimeError), findsOneWidget);
    expect(find.bySemanticsLabel('Giờ 09:00'), findsOneWidget);
    final save = find.widgetWithText(FilledButton, 'Lưu thay đổi');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
  });

  testWidgets('màn khác đè lên lúc đang nghe thì tắt micro', (tester) async {
    await open(tester);
    expect(speech.listening.value, isTrue);

    unawaited(
      GoRouter.of(tester.element(find.byType(VoiceScreen)))
          .push(Routes.summary),
    );
    await tester.pumpAndSettle();

    expect(speech.listening.value, isFalse);
    speech.say('x');
    await tester.pumpAndSettle();
    expect(ai.sent, isEmpty);
  });

  testWidgets('đóng màn lúc đang nghe: không chớp sang màn không nghe được', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.byTooltip('Đóng'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Đang nghe…'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('thẻ xóa lịch lặp: ghi kiểu lặp và mọi lần sau cũng mất', (
    tester,
  ) async {
    service = FakeReminderService([
      reminderAt('a', const Duration(days: 1), repeat: Repeat.daily),
    ]);
    ai.proposal = deleteProposal('a');
    await open(tester);
    await say(tester);

    expect(find.textContaining('Lặp lại: Hằng ngày'), findsOneWidget);
    expect(find.textContaining('mọi lần nhắc sau này'), findsOneWidget);
  });

  testWidgets('thẻ xóa lịch một lần: ghi Một lần, không nói về lần sau', (
    tester,
  ) async {
    ai.proposal = deleteProposal('a');
    await open(tester);
    await say(tester);

    expect(find.textContaining('Lặp lại: Một lần'), findsOneWidget);
    expect(find.textContaining('mọi lần nhắc sau này'), findsNothing);
  });

  testWidgets('thẻ xóa: hỏi lại kèm tên + giờ, Giữ lại thì thôi', (
    tester,
  ) async {
    ai.proposal = deleteProposal('a');
    await open(tester);
    await say(tester);

    expect(find.text('Xóa lịch này?'), findsOneWidget);
    expect(find.textContaining('CN 29/11, 12:00'), findsOneWidget);
    expect(find.textContaining('Bạn nói: "'), findsOneWidget);
    expect(writes(), isEmpty);

    await tap(tester, 'Giữ lại');

    expect(find.byType(VoiceScreen), findsNothing);
    expect(writes(), isEmpty);
  });

  testWidgets('thẻ xóa: bấm Xóa mới xóa, đặt lại báo thức', (tester) async {
    ai.proposal = deleteProposal('a');
    await open(tester);
    await say(tester);
    expect(alarms.alarms, isNotEmpty);

    await tap(tester, 'Xóa');

    expect(writes(), ['delete a']);
    expect(alarms.alarms, isEmpty);
    expect(find.text('Đã xóa lịch.'), findsOneWidget);
    expect(find.byType(VoiceScreen), findsNothing);
  });

  testWidgets('xóa lỗi: báo ngay trên hộp, bấm Xóa lại được', (tester) async {
    ai.proposal = deleteProposal('a');
    await open(tester);
    await say(tester);
    service.failure = ApiException.network;

    await tap(tester, 'Xóa');

    expect(find.text(ApiException.network.message), findsOneWidget);
    service.failure = null;
    await tap(tester, 'Xóa');
    expect(find.byType(VoiceScreen), findsNothing);
  });

  testWidgets('thẻ trả lời: hiện chữ, đọc to, đóng thì ngừng đọc', (
    tester,
  ) async {
    await open(tester);
    await say(tester, 'hôm nay có gì');

    expect(find.text('Hôm nay bạn có 2 lịch.'), findsOneWidget);
    expect(speaker.spoken, ['Hôm nay bạn có 2 lịch.']);

    await tap(tester, 'Đóng');

    expect(speaker.stops, 1);
    expect(find.byType(VoiceScreen), findsNothing);
  });

  testWidgets('trả lời: Nói tiếp thì nghe lại', (tester) async {
    await open(tester);
    await say(tester);

    await tap(tester, 'Nói tiếp');

    expect(find.text('Đang nghe…'), findsOneWidget);
    expect(speech.starts, 2);
  });

  testWidgets('id lạ: chỉ báo không tìm thấy', (tester) async {
    ai.proposal = deleteProposal('la');
    await open(tester);
    await say(tester);

    expect(find.text(notFoundAnswer), findsOneWidget);
    expect(find.text('Xóa'), findsNothing);
    expect(writes(), isEmpty);
  });

  testWidgets('AI lỗi: mở form tay điền sẵn câu nói và có banner', (
    tester,
  ) async {
    ai.failure = const ApiException(
      message: 'm',
      code: 'AI_UNAVAILABLE',
      statusCode: 502,
    );
    await open(tester);
    await say(tester, 'mai gọi mẹ');

    expect(find.byType(ReminderFormScreen), findsOneWidget);
    expect(find.text('Trợ lý AI đang lỗi'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(find.byKey(title)).initialValue,
      'mai gọi mẹ',
    );
    expect(writes(), isEmpty);

    await tap(tester, 'Lưu lịch');

    expect(service.created.single.title, 'mai gọi mẹ');
    expect(find.byType(ReminderFormScreen), findsNothing);
    expect(find.byType(VoiceScreen), findsNothing);
  });

  testWidgets('máy không có bộ nhận giọng nói: mở form tay, quay lại về '
      'danh sách', (tester) async {
    speech.failure = SpeechFailure.unavailable;
    await open(tester);

    expect(find.byType(ReminderFormScreen), findsOneWidget);
    expect(find.text('Máy không nhận được giọng nói'), findsOneWidget);

    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();
    expect(find.text('Nhấn và nói'), findsOneWidget);
  });

  testWidgets('chưa cho micro: giải thích, cho phép rồi nghe', (tester) async {
    final gateway = FakePermissionGateway(missing: {AppPermission.microphone});
    speech = FakeSpeechInput(
      micAllowed: () => gateway.isGranted(AppPermission.microphone),
    );
    await open(tester, gateway: gateway);

    expect(find.text('Chưa dùng được micro'), findsOneWidget);
    expect(find.text('Gõ tay'), findsOneWidget);

    await tap(tester, 'Cho phép micro');

    expect(find.text('Đang nghe…'), findsOneWidget);
  });

  testWidgets('không nghe thấy gì: Nói lại hoặc Gõ tay', (tester) async {
    await open(tester);
    speech.emit(const SpeechDone());
    await tester.pumpAndSettle();

    expect(find.text('Chưa nghe thấy gì'), findsOneWidget);
    await tap(tester, 'Nói lại');
    expect(find.text('Đang nghe…'), findsOneWidget);

    await tap(tester, 'Gõ tay');
    expect(find.byType(ReminderFormScreen), findsOneWidget);
  });

  testWidgets('đóng lúc đang nghe thì tắt micro', (tester) async {
    await open(tester);

    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();

    expect(find.byType(VoiceScreen), findsNothing);
    expect(speech.listening.value, isFalse);
    expect(speech.cancels, greaterThan(0));
  });

  testWidgets('hết phiên khi đang gửi: về đăng nhập, không mở form', (
    tester,
  ) async {
    final gate = Completer<void>();
    ai
      ..gate = gate.future
      ..failure = const ApiException(
        message: 'm',
        code: 'REFRESH_TOKEN_INVALID',
        statusCode: 401,
      );
    await open(tester);
    speech.say('x');
    await tester.pump();
    // Interceptor báo hết phiên trước khi lỗi về tới màn
    ProviderScope.containerOf(tester.element(find.byType(VoiceScreen)))
        .read(authStatusProvider.notifier)
        .markSessionExpired();
    gate.complete();
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(ReminderFormScreen), findsNothing);
  });

  testWidgets('route /voice mở thẳng cũng nghe', (tester) async {
    final container = testContainer(service: service, speech: speech);
    await pumpApp(tester, container);
    await tester.pumpAndSettle();

    container.read(routerProvider).go(Routes.voice);
    await tester.pumpAndSettle();

    expect(speech.starts, 1);
    expect(container.read(authStatusProvider), AuthStatus.signedIn);
  });
}
