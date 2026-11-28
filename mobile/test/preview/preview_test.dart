import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/google_auth/google_auth_client.dart';
import 'package:sayremind/services/api_client.dart';
import 'package:sayremind/services/api_exception.dart';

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
