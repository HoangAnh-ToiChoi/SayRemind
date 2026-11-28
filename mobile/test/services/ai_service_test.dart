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

  test('tóm tắt: gửi timezone, đọc câu và danh sách', () async {
    final adapter = FakeAdapter(
      (_) async => ok({
        'text': 'Có một việc.',
        'items': [
          {'id': 'a', 'title': 'Họp', 'time': '2026-11-28T08:00:00.000Z'},
        ],
      }),
    );

    final summary = await build(adapter).summary('Asia/Ho_Chi_Minh');

    expect(adapter.requests.single.path, '/ai/summary');
    expect(adapter.requests.single.body, {'timezone': 'Asia/Ho_Chi_Minh'});
    expect(summary.text, 'Có một việc.');
    expect(summary.items.single.time, DateTime.utc(2026, 11, 28, 8));
  });

  test('tóm tắt sai dạng thành lỗi invalidResponse', () async {
    for (final data in [
      {'text': 'x'},
      {
        'text': 'x',
        'items': [
          {'id': 'a', 'title': 'b', 'time': 'mai'},
        ],
      },
    ]) {
      final service = build(FakeAdapter((_) async => ok(data)));

      await expectLater(service.summary('UTC'), throwsA(isA<ApiException>()));
    }
  });
}
