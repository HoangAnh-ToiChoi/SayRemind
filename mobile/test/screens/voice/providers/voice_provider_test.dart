import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/permissions/app_permission.dart';
import 'package:sayremind/core/speech/speech_input.dart';
import 'package:sayremind/screens/voice/helpers/voice_card.dart';
import 'package:sayremind/screens/voice/providers/voice_provider.dart';
import 'package:sayremind/screens/voice/providers/voice_state.dart';
import 'package:sayremind/services/ai_service.dart';
import 'package:sayremind/services/api_exception.dart';

import '../../../../preview/fake_permissions.dart';
import '../../../../preview/fake_speaker.dart';
import '../../../../preview/fake_speech_input.dart';
import '../../../helpers/fake_ai_service.dart';
import '../../../helpers/fake_reminder_service.dart';
import '../../../helpers/pump_app.dart';

void main() {
  // Bộ theo dõi vòng đời app cần binding
  TestWidgetsFlutterBinding.ensureInitialized();

  final saved = reminderAt('a', const Duration(days: 1), title: 'Đi nha sĩ');
  late FakeReminderService reminders;
  late FakeSpeechInput speech;
  late FakeAiService ai;
  late FakeSpeaker speaker;
  late FakePermissionGateway permissions;
  late ProviderContainer container;
  late ProviderSubscription<VoiceState> screen;

  setUp(() {
    reminders = FakeReminderService([saved]);
    speech = FakeSpeechInput();
    ai = FakeAiService();
    speaker = FakeSpeaker();
    permissions = FakePermissionGateway(missing: {AppPermission.microphone});
  });

  VoiceState state() => screen.read();
  VoiceNotifier voice() => container.read(voiceProvider.notifier);

  Future<void> open() async {
    container = testContainer(
      service: reminders,
      speech: speech,
      ai: ai,
      speaker: speaker,
      permissions: permissions,
    );
    screen = container.listen(voiceProvider, (_, _) {});
    await pumpEventQueue();
  }

  Future<void> say(String text) async {
    speech.say(text);
    await pumpEventQueue();
  }

  VoiceCard card() => (state() as VoiceProposal).card;

  test('mở màn là nghe ngay, chữ hiện dần, chưa gửi gì', () async {
    await open();

    expect(speech.starts, 1);
    speech.emit(const SpeechWords('mai đi'));
    speech.emit(const SpeechLevel(0.5));

    final listening = state() as VoiceListening;
    expect(listening.text, 'mai đi');
    expect(listening.level, 0.5);
    expect(ai.sent, isEmpty);
  });

  test('nói xong gửi câu + múi giờ, trong lúc chờ là đang hiểu', () async {
    final gate = Completer<void>();
    ai.gate = gate.future;
    await open();

    await say('  mai đi nha sĩ ');

    expect((state() as VoiceThinking).heard, 'mai đi nha sĩ');
    expect(ai.sent, [('mai đi nha sĩ', 'Asia/Ho_Chi_Minh')]);
    gate.complete();
    await pumpEventQueue();
    expect(state(), isA<VoiceProposal>());
  });

  test('bản chốt rồi tới báo xong chỉ gửi một lần', () async {
    await open();

    await say('mai đi nha sĩ');
    speech.emit(const SpeechDone());
    await pumpEventQueue();

    expect(ai.sent, hasLength(1));
  });

  test('câu quá dài bị cắt còn 500 ký tự', () async {
    await open();

    await say('a' * 600);

    expect(ai.sent.single.$1, hasLength(500));
  });

  test('nhánh tạo: có thẻ, chưa lưu gì', () async {
    ai.proposal = createProposal;
    await open();

    await say('x');

    expect(card(), isA<CreateCard>());
    expect(reminders.calls, isNot(contains('create')));
  });

  test('nhánh sửa và xóa dùng lịch trên máy, chưa gọi API sửa', () async {
    ai.proposal = updateProposal('a');
    await open();
    await say('x');
    expect((card() as UpdateCard).original.id, 'a');

    ai.proposal = deleteProposal('a');
    await voice().listen();
    await say('x');

    expect((card() as DeleteCard).reminder.id, 'a');
    expect(reminders.calls, everyElement('list'));
  });

  test('id chưa có trên máy: tải lại danh sách rồi mới tra', () async {
    ai.proposal = deleteProposal('moi');
    await open();
    reminders.items.add(reminderAt('moi', const Duration(days: 2)));

    await say('x');

    expect((card() as DeleteCard).reminder.id, 'moi');
  });

  test('id không ai biết: chỉ trả lời, không đụng gì', () async {
    ai.proposal = deleteProposal('la');
    await open();

    await say('x');

    expect((card() as AnswerCard).text, notFoundAnswer);
    expect(reminders.calls, everyElement('list'));
  });

  test('nhánh trả lời: đọc to, rời màn thì ngừng đọc', () async {
    await open();
    await say('hôm nay có gì');

    expect(speaker.spoken, ['Hôm nay bạn có 2 lịch.']);
    expect(speaker.stops, 0);

    screen.close();
    await pumpEventQueue();

    expect(speaker.stops, 1);
  });

  test('nói tiếp sau câu trả lời thì ngừng đọc rồi mới nghe', () async {
    await open();
    await say('x');

    await voice().listen();

    expect(speaker.stops, 1);
    expect(state(), isA<VoiceListening>());
    expect(speech.starts, 2);
  });

  test('bấm nói lại hai lần chỉ mở micro một lần', () async {
    await open();
    await say('x');

    await Future.wait([voice().listen(), voice().listen()]);

    expect(speech.starts, 2);
  });

  final fallbacks = {
    'AI lỗi': const ApiException(
      message: 'm',
      code: 'AI_UNAVAILABLE',
      statusCode: 502,
    ),
    'hết lượt': const ApiException(
      message: 'm',
      code: 'AI_QUOTA_EXCEEDED',
      statusCode: 429,
    ),
    'mất mạng': ApiException.network,
    'dữ liệu hỏng': ApiException.invalidResponse,
  };
  for (final entry in fallbacks.entries) {
    test('${entry.key}: sang form tay, giữ câu nói', () async {
      ai.failure = entry.value;
      await open();

      await say('mai gọi mẹ');

      final fallback = (state() as VoiceFallback).entry;
      expect(fallback.text, 'mai gọi mẹ');
      expect(fallback.notice, isNotNull);
    });
  }

  test('payload sai dạng cũng sang form tay', () async {
    ai.proposal = const AiProposal(action: 'create', payload: {});
    await open();

    await say('mai gọi mẹ');

    expect((state() as VoiceFallback).entry.text, 'mai gọi mẹ');
  });

  test('hết phiên: không mở form, báo đăng nhập lại', () async {
    ai.failure = const ApiException(
      message: 'm',
      code: 'REFRESH_TOKEN_INVALID',
      statusCode: 401,
    );
    await open();

    await say('x');

    expect((state() as VoiceProblem).issue, VoiceIssue.sessionExpired);
  });

  test('chưa cho micro: báo, cho phép rồi thì nghe lại', () async {
    speech = FakeSpeechInput(
      micAllowed: () => permissions.isGranted(AppPermission.microphone),
    );
    await open();
    expect((state() as VoiceProblem).issue, VoiceIssue.permissionDenied);

    await voice().allowMicrophone();
    await pumpEventQueue();

    expect(permissions.requested, [AppPermission.microphone]);
    expect(state(), isA<VoiceListening>());
    expect(speech.starts, 2);
  });

  test('máy không có bộ nhận giọng nói: sang form tay', () async {
    speech.failure = SpeechFailure.unavailable;

    await open();

    expect((state() as VoiceFallback).entry.notice, isNotNull);
  });

  test('im lặng (xong mà không có chữ): không gửi gì', () async {
    await open();

    speech.emit(const SpeechDone());

    expect((state() as VoiceProblem).issue, VoiceIssue.nothingHeard);
    expect(ai.sent, isEmpty);
  });

  test('lỗi không khớp lời nhưng đã có chữ thì vẫn gửi', () async {
    await open();
    speech.emit(const SpeechWords('mai họp'));

    speech.emit(const SpeechError(SpeechFailure.noSpeech));
    await pumpEventQueue();

    expect(ai.sent.single.$1, 'mai họp');
  });

  test('nhận giọng nói mất mạng: báo, gõ tay giữ chữ đã nghe', () async {
    await open();
    speech.emit(const SpeechWords('mai họp'));
    speech.emit(const SpeechError(SpeechFailure.network));
    expect((state() as VoiceProblem).issue, VoiceIssue.offline);

    voice().typeInstead();

    final entry = (state() as VoiceFallback).entry;
    expect(entry.text, 'mai họp');
    expect(entry.notice, isNull);
  });

  test('bấm Xong khi chưa nói gì: không gửi', () async {
    await open();

    await voice().finish();

    expect((state() as VoiceProblem).issue, VoiceIssue.nothingHeard);
    expect(speech.cancels, greaterThan(0));
  });

  test('bấm Xong khi đang nói: chờ bản chốt rồi gửi', () async {
    await open();
    speech.emit(const SpeechWords('mai họp'));

    await voice().finish();
    await pumpEventQueue();

    expect(speech.stops, 1);
    expect(ai.sent.single.$1, 'mai họp');
  });

  for (final action in ['delete', 'update']) {
    test('$action: tải lại để tra lịch mà lỗi thì báo lỗi mạng', () async {
      ai.proposal = action == 'delete'
          ? deleteProposal('moi')
          : updateProposal('moi');
      await open();
      reminders.failure = ApiException.network;

      await say('x');

      expect((card() as AnswerCard).text, ApiException.network.message);
    });
  }

  test('rời màn lúc đang nghe thì tắt micro', () async {
    await open();

    screen.close();
    await pumpEventQueue();

    expect(speech.cancels, greaterThan(0));
    expect(speech.listening.value, isFalse);
  });

  test('rời màn lúc đang chờ AI: bỏ kết quả, không lỗi', () async {
    final gate = Completer<void>();
    ai.gate = gate.future;
    await open();
    await say('x');

    screen.close();
    await pumpEventQueue();
    gate.complete();
    await pumpEventQueue();

    expect(speaker.spoken, isEmpty);
  });

  test('app xuống nền lúc đang nghe thì tắt micro', () async {
    await open();

    voice().pause();

    expect((state() as VoiceProblem).issue, VoiceIssue.nothingHeard);
    expect(speech.listening.value, isFalse);
    speech.say('x');
    await pumpEventQueue();
    expect(ai.sent, isEmpty);
  });
}
