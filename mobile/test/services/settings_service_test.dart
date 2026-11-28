import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/services/api_client.dart';
import 'package:sayremind/services/api_exception.dart';
import 'package:sayremind/services/settings_service.dart';

import '../helpers/fake_adapter.dart';
import '../helpers/fake_auth_storage.dart';

void main() {
  const body = {
    'summary_time': '06:30',
    'summary_enabled': true,
    'timezone': 'Asia/Ho_Chi_Minh',
  };

  (ApiSettingsService, FakeAdapter) build(Object? data) {
    final adapter = FakeAdapter((_) async => ok(data));
    final client = ApiClient(
      storage: FakeAuthStorage(),
      onSignedOut: () {},
      adapter: adapter,
    );
    return (ApiSettingsService(client), adapter);
  }

  test('GET và PATCH /settings', () async {
    final (service, adapter) = build(body);

    expect((await service.get()).summaryHour, 6);
    await service.update({'summary_enabled': false});

    expect(adapter.requests.map((r) => r.path), ['/settings', '/settings']);
    expect(adapter.requests.last.body, {'summary_enabled': false});
  });

  test('dữ liệu sai dạng thành ApiException', () async {
    for (final data in [
      null,
      {'summary_time': 'x'},
    ]) {
      final (service, _) = build(data);

      await expectLater(service.get(), throwsA(isA<ApiException>()));
    }
  });
}
