import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/reminders/reminder_draft.dart';
import 'package:sayremind/services/api_client.dart';
import 'package:sayremind/services/api_exception.dart';
import 'package:sayremind/services/reminder_service.dart';

import '../helpers/fake_adapter.dart';
import '../helpers/fake_auth_storage.dart';

const row = {
  'id': 'a',
  'user_id': 'u',
  'title': 'Họp',
  'note': null,
  'remind_at': '2027-01-01T10:00:00+07:00',
  'repeat': 'weekly',
  'done': false,
  'next_at': null,
};

void main() {
  ReminderService build(FakeAdapter adapter) => ApiReminderService(
    ApiClient(
      storage: FakeAuthStorage(),
      onSignedOut: () {},
      baseUrl: 'http://test/api',
      adapter: adapter,
    ),
  );

  test('list đọc lịch và đổi giờ về UTC', () async {
    final items = await build(FakeAdapter((_) async => ok([row]))).list();

    expect(items.single.remindAt, DateTime.utc(2027, 1, 1, 3));
    expect(items.single.repeat.name, 'weekly');
  });

  test('đúng đường dẫn và thân cho từng thao tác', () async {
    final seen = <String>[];
    final adapter = FakeAdapter((o) async {
      seen.add('${o.method} ${o.path}');
      return ok(row);
    });
    final service = build(adapter);

    await service.create(
      ReminderDraft(title: 'Họp', remindAt: DateTime.utc(2027)),
    );
    await service.update('a', {'title': 'B'});
    await service.markDone('a');
    await service.delete('a/b');

    expect(seen, [
      'POST /reminders',
      'PATCH /reminders/a',
      'PATCH /reminders/a/done',
      'DELETE /reminders/a%2Fb',
    ]);
    expect(adapter.requests.first.body, {
      'title': 'Họp',
      'note': null,
      'remind_at': '2027-01-01T00:00:00.000Z',
      'repeat': 'none',
    });
  });

  for (final bad in <Object>[
    {'id': 'a'},
    [
      {...row, 'repeat': 'yearly'},
    ],
    [
      {...row, 'remind_at': 'hôm qua'},
    ],
  ]) {
    test('dữ liệu hỏng thành INVALID_RESPONSE: $bad', () async {
      await expectLater(
        build(FakeAdapter((_) async => ok(bad))).list(),
        throwsA(ApiException.invalidResponse),
      );
    });
  }
}
