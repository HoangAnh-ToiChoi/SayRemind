import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/services/ai_service.dart';
import 'package:sayremind/services/api_client.dart';
import 'package:sayremind/services/api_exception.dart';

import '../helpers/fake_adapter.dart';
import '../helpers/fake_auth_storage.dart';

void main() {
  AiService build(FakeAdapter adapter) => ApiAiService(
    ApiClient(
      storage: FakeAuthStorage(),
      onSignedOut: () {},
      baseUrl: 'http://test/api',
      adapter: adapter,
    ),
  );

  test('gửi text + timezone tới /ai/command, đọc action và payload', () async {
    final adapter = FakeAdapter(
      (_) async => ok({
        'action': 'answer',
        'payload': {'text': 'Chào'},
      }),
    );

    final proposal = await build(adapter)
        .command('mai họp', 'Asia/Ho_Chi_Minh');

    expect(adapter.requests.single.path, '/ai/command');
    expect(adapter.requests.single.body, {
      'text': 'mai họp',
      'timezone': 'Asia/Ho_Chi_Minh',
    });
    expect(proposal.action, 'answer');
    expect(proposal.payload, {'text': 'Chào'});
  });

  test('data sai dạng thành lỗi invalidResponse', () async {
    final service = build(FakeAdapter((_) async => ok({'action': 'create'})));

    await expectLater(
      service.command('a', 'UTC'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.code,
          'code',
          ApiException.invalidResponseCode,
        ),
      ),
    );
  });

  test('lỗi backend giữ mã ở trường error', () async {
    final service = build(
      FakeAdapter((_) async => apiError(502, 'AI_UNAVAILABLE', code: 502)),
    );

    await expectLater(
      service.command('a', 'UTC'),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', 'AI_UNAVAILABLE'),
      ),
    );
  });
}
