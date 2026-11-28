import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/reminders/reminders_provider.dart';
import 'package:sayremind/services/api_exception.dart';

import '../../../preview/fake_alarm_gateway.dart';
import '../../../preview/memory_reminder_store.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  final one = reminderAt('a', const Duration(hours: 1));

  test('xong lúc mất mạng vào hàng chờ, làm mới thì gửi lại', () async {
    final service = FakeReminderService([one]);
    final store = MemoryReminderStore();
    final alarms = MemoryAlarmGateway();
    final container = testContainer(
      service: service,
      store: store,
      alarms: alarms,
    );
    container.listen(remindersProvider, (_, _) {});
    await pumpEventQueue();
    expect(alarms.alarms, hasLength(1));

    service.failure = ApiException.network;
    final notifier = container.read(remindersProvider.notifier);
    await notifier.markDone('a');
    await pumpEventQueue();

    expect(await store.pendingDone(), ['a']);
    expect(container.read(remindersProvider).value?.items, isEmpty);
    expect(alarms.alarms, isEmpty);

    service
      ..failure = null
      ..calls.clear();
    await notifier.refresh();

    expect(service.calls, ['done a', 'list']);
    expect(await store.pendingDone(), isEmpty);
  });

  for (final status in [401, 429, 502]) {
    test('xong gặp lỗi tạm $status cũng vào hàng chờ', () async {
      final service = FakeReminderService([one]);
      final store = MemoryReminderStore();
      final container = testContainer(service: service, store: store);
      container.listen(remindersProvider, (_, _) {});
      await pumpEventQueue();
      service.failure = ApiException(
        message: 'Tạm lỗi',
        code: 'TEMP',
        statusCode: status,
      );

      await container.read(remindersProvider.notifier).markDone('a');

      expect(await store.pendingDone(), ['a']);
      expect(container.read(remindersProvider).value?.items, isEmpty);
    });
  }

  test('server từ chối hẳn thì không vào hàng chờ', () async {
    final service = FakeReminderService([one]);
    final store = MemoryReminderStore();
    final container = testContainer(service: service, store: store);
    container.listen(remindersProvider, (_, _) {});
    await pumpEventQueue();
    const rejected = ApiException(message: 'Sai', code: 'BAD', statusCode: 400);
    service.failure = rejected;

    await expectLater(
      container.read(remindersProvider.notifier).markDone('a'),
      throwsA(rejected),
    );
    expect(await store.pendingDone(), isEmpty);
  });

  test('server còn báo lỗi tạm thời thì lịch đã xong vẫn ẩn', () async {
    final service = _DoneFails([one]);
    final store = MemoryReminderStore();
    await store.addPendingDone('a');
    final container = testContainer(service: service, store: store);
    container.listen(remindersProvider, (_, _) {});
    await pumpEventQueue();

    expect(container.read(remindersProvider).value?.items, isEmpty);
    expect(await store.pendingDone(), ['a']);
  });
}

class _DoneFails extends FakeReminderService {
  _DoneFails(super.items);

  @override
  Future<Never> markDone(String id) async => throw const ApiException(
    message: 'Máy chủ lỗi',
    code: 'INTERNAL',
    statusCode: 500,
  );
}
