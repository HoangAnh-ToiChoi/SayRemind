import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/google_auth/google_auth_client.dart';
import 'package:sayremind/core/reminders/reminder_draft.dart';
import 'package:sayremind/core/speech/speech_input.dart';
import 'package:sayremind/services/ai_service.dart';
import 'package:sayremind/services/api_client.dart';
import 'package:sayremind/services/api_exception.dart';
import 'package:sayremind/services/auth_service.dart';
import 'package:sayremind/services/settings_service.dart';
import 'package:sayremind/services/reminder_service.dart';

import '../../preview/fake_api_adapter.dart';
import '../../preview/fake_auth_storage.dart';
import '../../preview/fake_google_auth_client.dart';
import '../../preview/fake_reminders_backend.dart';
import '../../preview/fake_speech_input.dart';
import '../../preview/preview_options.dart';
import '../../preview/speech_panel.dart';

void main() {
  ApiClient build(PreviewState state) => ApiClient(
    storage: MemoryAuthStorage(signedIn: true),
    onSignedOut: () {},
    baseUrl: 'https://preview.invalid/api',
    adapter: PreviewApiAdapter(state, latency: Duration.zero),
  );

  group('tham số URL', () {
    test('không có tham số thì có dữ liệu và đã đăng nhập', () {
      final options = PreviewOptions.fromUri(Uri.parse('http://x/#/'));

      expect(options.state, PreviewState.data);
      expect(options.signedIn, isTrue);
    });

    test('đọc state và auth đứng trước dấu #', () {
      final options = PreviewOptions.fromUri(
        Uri.parse('http://x/?state=empty&auth=out#/settings'),
      );

      expect(options.state, PreviewState.empty);
      expect(options.signedIn, isFalse);
    });

    test('state lạ thì dùng data', () {
      final options = PreviewOptions.fromUri(Uri.parse('http://x/?state=zzz'));

      expect(options.state, PreviewState.data);
    });
  });

  group('ảnh, quyền và hướng dẫn giả', () {
    PreviewOptions read(String query) =>
        PreviewOptions.fromUri(Uri.parse('http://x/?$query'));

    test('đọc ?avatar=, ?perm=ok và ?guide=1', () {
      expect(read('avatar=photo').avatar, PreviewAvatar.photo);
      expect(read('avatar=broken').avatar, PreviewAvatar.broken);
      expect(read('avatar=zzz').avatar, PreviewAvatar.none);
      expect(read('perm=ok').allGranted, isTrue);
      expect(read('guide=1').guide, isTrue);
      expect(read('').allGranted, isFalse);
      expect(read('').guide, isFalse);
    });

    test('hồ sơ giả đọc được bằng service thật', () async {
      final api = ApiClient(
        storage: MemoryAuthStorage(signedIn: true),
        onSignedOut: () {},
        baseUrl: 'https://preview.invalid/api',
        adapter: PreviewApiAdapter(
          PreviewState.data,
          hasAvatar: true,
          latency: Duration.zero,
        ),
      );

      final profile = await ApiAuthService(api).me();

      expect(profile?.fullName, 'Nguyễn Văn An');
      expect(profile?.avatarUrl, startsWith('https://'));
    });
  });

  group('đăng nhập giả', () {
    test('?login=fail thì Google giả báo lỗi', () async {
      final options = PreviewOptions.fromUri(
        Uri.parse('http://x/?auth=out&login=fail'),
      );
      final client = PreviewGoogleAuthClient(
        fails: options.loginFails,
        latency: Duration.zero,
      );

      await expectLater(
        client.requestIdToken(),
        throwsA(isA<GoogleAuthException>()),
      );
    });

    test('bình thường thì có idToken', () async {
      final client = PreviewGoogleAuthClient(latency: Duration.zero);

      expect(await client.requestIdToken(), isNotNull);
    });
  });

  group('lịch giả thêm / sửa / xóa thật trong bộ nhớ', () {
    test('đi hết một vòng', () async {
      final service = ApiReminderService(build(PreviewState.empty));
      final at = DateTime.now().add(const Duration(days: 1));

      final saved = await service.create(
        ReminderDraft(title: 'A', remindAt: at),
      );
      await service.update(saved.id, {'title': 'B'});
      expect((await service.list()).single.title, 'B');

      await service.markDone(saved.id);
      expect(await service.list(), isEmpty);

      await service.delete(saved.id);
      await expectLater(
        service.delete(saved.id),
        throwsA(
          isA<ApiException>().having(
            (e) => e.code,
            'code',
            'REMINDER_NOT_FOUND',
          ),
        ),
      );
    });

    test('giờ đã qua bị từ chối như backend thật', () async {
      final service = ApiReminderService(build(PreviewState.data));

      await expectLater(
        service.create(
          ReminderDraft(
            title: 'A',
            remindAt: DateTime.now().subtract(const Duration(hours: 1)),
          ),
        ),
        throwsA(
          isA<ApiException>().having((e) => e.code, 'code', 'REMINDER_IN_PAST'),
        ),
      );
    });

    test('?cache=1 đọc được', () {
      expect(
        PreviewOptions.fromUri(Uri.parse('http://x/?cache=1')).cached,
        isTrue,
      );
    });
  });

  group('giọng nói và AI giả', () {
    ApiAiService ai({
      PreviewAi? mode,
      PreviewState state = PreviewState.data,
    }) => ApiAiService(
      ApiClient(
        storage: MemoryAuthStorage(signedIn: true),
        onSignedOut: () {},
        baseUrl: 'https://preview.invalid/api',
        adapter: PreviewApiAdapter(
          state,
          ai: mode ?? PreviewAi.ok,
          latency: Duration.zero,
        ),
      ),
    );

    test('đọc ?ai= và ?mic=, giá trị lạ thì bình thường', () {
      PreviewOptions read(String query) =>
          PreviewOptions.fromUri(Uri.parse('http://x/?$query'));

      expect(read('ai=down').ai, PreviewAi.down);
      expect(read('ai=quota').ai, PreviewAi.quota);
      expect(read('ai=offline').ai, PreviewAi.offline);
      expect(read('ai=zzz').ai, PreviewAi.ok);
      expect(read('mic=denied').mic, PreviewMic.denied);
      expect(read('mic=silent').mic, PreviewMic.silent);
      expect(read('mic=unavailable').mic, PreviewMic.unavailable);
      expect(read('').mic, PreviewMic.ok);
    });

    final sentences = {
      'Chiều mai nhắc tôi đi nha sĩ': 'create',
      'Dời họp nhóm sang ngày mai': 'update',
      'Xóa lịch gọi điện cho mẹ': 'delete',
      'Hôm nay tôi có lịch gì?': 'answer',
    };
    for (final entry in sentences.entries) {
      test('"${entry.key}" ra thẻ ${entry.value}', () async {
        final proposal = await ai().command(entry.key, 'Asia/Ho_Chi_Minh');

        expect(proposal.action, entry.value);
      });
    }

    test('sửa và xóa nhắm đúng lịch được nhắc tên', () async {
      final service = ai();

      final update = await service.command('dời họp nhóm', 'UTC');
      final delete = await service.command('xóa gọi điện cho mẹ', 'UTC');

      expect(update.payload['id'], endsWith('2'));
      expect(delete.payload['id'], endsWith('3'));
    });

    test('không còn lịch nào thì trả lời không tìm thấy', () async {
      final proposal = await ai(state: PreviewState.empty)
          .command('xóa lịch họp', 'UTC');

      expect(proposal.action, 'answer');
    });

    final failures = {
      PreviewAi.down: 'AI_UNAVAILABLE',
      PreviewAi.quota: 'AI_QUOTA_EXCEEDED',
      PreviewAi.offline: ApiException.networkCode,
    };
    for (final entry in failures.entries) {
      test('ai=${entry.key.name} thành lỗi ${entry.value}', () async {
        await expectLater(
          ai(mode: entry.key).command('x', 'UTC'),
          throwsA(
            isA<ApiException>().having((e) => e.code, 'code', entry.value),
          ),
        );
      });
    }

    testWidgets('ô gõ chỉ hiện khi đang nghe, bấm Nói thì gửi câu', (
      tester,
    ) async {
      final speech = FakeSpeechInput();
      final events = <SpeechEvent>[];
      await tester.pumpWidget(
        PreviewSpeechFrame(speech: speech, child: const SizedBox.expand()),
      );
      expect(find.byType(TextField), findsNothing);

      await speech.start(events.add);
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'mai họp');
      await tester.tap(find.text('Nói'));
      await tester.pump(const Duration(seconds: 1));

      final last = events.whereType<SpeechWords>().last;
      expect((last.text, last.isFinal), ('mai họp', true));
      expect(find.byType(TextField), findsNothing);
    });
  });

  group('tóm tắt, cài đặt và tài khoản giả', () {
    test('đọc ?delete=fail và ?unsent=1', () {
      PreviewOptions read(String query) =>
          PreviewOptions.fromUri(Uri.parse('http://x/?$query'));

      expect(read('delete=fail').deleteFails, isTrue);
      expect(read('unsent=1').unsent, isTrue);
      expect(read('').deleteFails, isFalse);
      expect(read('').unsent, isFalse);
    });

    test('cài đặt sửa được và nhớ trong phiên xem thử', () async {
      final service = ApiSettingsService(build(PreviewState.data));

      await service.update({'summary_time': '06:30'});

      expect((await service.get()).summaryTime, '06:30');
    });

    test('tóm tắt đọc được bằng service thật', () async {
      final data = await ApiAiService(build(PreviewState.data)).summary('UTC');
      final empty = await ApiAiService(build(PreviewState.empty))
          .summary('UTC');

      expect(data.text, startsWith('Hôm nay bạn'));
      expect(empty.items, isEmpty);
    });

    test('?ai=down cũng làm tóm tắt lỗi', () async {
      final service = ApiAiService(
        ApiClient(
          storage: MemoryAuthStorage(signedIn: true),
          onSignedOut: () {},
          baseUrl: 'https://preview.invalid/api',
          adapter: PreviewApiAdapter(
            PreviewState.data,
            ai: PreviewAi.down,
            latency: Duration.zero,
          ),
        ),
      );

      await expectLater(service.summary('UTC'), throwsA(isA<ApiException>()));
    });

    test('đăng xuất, xóa tài khoản thành công và thất bại', () async {
      final ok = ApiAuthService(build(PreviewState.data));
      await ok.logout();
      await ok.deleteAccount();

      final failing = ApiAuthService(
        ApiClient(
          storage: MemoryAuthStorage(signedIn: true),
          onSignedOut: () {},
          baseUrl: 'https://preview.invalid/api',
          adapter: PreviewApiAdapter(
            PreviewState.data,
            deleteFails: true,
            latency: Duration.zero,
          ),
        ),
      );
      await expectLater(failing.deleteAccount(), throwsA(isA<ApiException>()));
    });

    test('?unsent=1: nút Xong giả giữ nguyên trong hàng chờ', () async {
      final service = ApiReminderService(build(PreviewState.data));

      await expectLater(
        service.markDone(unsentDoneId),
        throwsA(
          isA<ApiException>().having((e) => e.isTemporary, 'tạm thời', isTrue),
        ),
      );
    });
  });

  group('API giả', () {
    test('data trả danh sách mẫu, empty trả rỗng', () async {
      expect(await build(PreviewState.data).get('/reminders'), isNotEmpty);
      expect(await build(PreviewState.empty).get('/reminders'), isEmpty);
    });

    test('error thành ApiException', () async {
      await expectLater(
        build(PreviewState.error).get('/reminders'),
        throwsA(isA<ApiException>()),
      );
    });

    test('loading không bao giờ trả lời', () async {
      var answered = false;
      build(PreviewState.loading)
          .get('/reminders')
          .then((_) => answered = true);
      await pumpEventQueue();

      expect(answered, isFalse);
    });
  });
}
