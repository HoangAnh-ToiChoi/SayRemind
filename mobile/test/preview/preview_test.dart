import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/google_auth/google_auth_client.dart';
import 'package:sayremind/services/api_client.dart';
import 'package:sayremind/services/api_exception.dart';
import 'package:sayremind/core/reminders/reminder_draft.dart';
import 'package:sayremind/services/reminder_service.dart';

import '../../preview/fake_api_adapter.dart';
import '../../preview/fake_auth_storage.dart';
import '../../preview/fake_google_auth_client.dart';
import '../../preview/preview_options.dart';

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
