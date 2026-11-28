import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/local_db/local_db_providers.dart';
import 'package:sayremind/core/reminders/reminder_draft.dart';
import 'package:sayremind/core/reminders/reminders_provider.dart';
import 'package:sayremind/services/api_exception.dart';

import '../../../preview/memory_reminder_store.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  final cachedOne = reminderAt('cu', const Duration(hours: 1));
  final remoteOne = reminderAt('moi', const Duration(hours: 2));

  late FakeReminderService service;
  late MemoryReminderStore store;
  late ProviderContainer container;

  void start({bool cached = false}) {
    store = MemoryReminderStore([if (cached) cachedOne]);
    container = testContainer(service: service, store: store);
    container.listen(remindersProvider, (_, _) {});
  }

  setUp(() => service = FakeReminderService([remoteOne]));

  List<String>? shownIds() =>
      container.read(remindersProvider).value?.items.map((r) => r.id).toList();

  Future<List<String>> savedIds() async =>
      (await store.readAll()).map((r) => r.id).toList();

  RemindersNotifier notifier() => container.read(remindersProvider.notifier);

  test('hiện bản lưu trước, có kết quả server thì thay cả bản lưu', () async {
    final gate = Completer<void>();
    service.gate = gate.future;
    start(cached: true);
    await pumpEventQueue();

    expect(shownIds(), ['cu']);
    expect(container.read(remindersProvider).value?.syncing, isTrue);
    expect(service.calls, ['list']);

    gate.complete();
    await pumpEventQueue();

    expect(shownIds(), ['moi']);
    expect(container.read(remindersProvider).value?.syncing, isFalse);
    expect(await savedIds(), ['moi']);
  });

  test('API lỗi thì giữ bản lưu và báo lỗi đồng bộ', () async {
    service.failure = ApiException.network;
    start(cached: true);
    await pumpEventQueue();

    final state = container.read(remindersProvider).value;
    expect(shownIds(), ['cu']);
    expect(state?.syncError, ApiException.network);
    expect(state?.syncing, isFalse);
    expect(await savedIds(), ['cu']);
  });

  test('không có bản lưu mà API lỗi thì lỗi, thử lại thì có', () async {
    service.failure = ApiException.network;
    start();
    await pumpEventQueue();

    expect(container.read(remindersProvider).hasError, isTrue);
    expect(shownIds(), isNull);

    service.failure = null;
    await notifier().refresh();

    expect(shownIds(), ['moi']);
  });

  test('đăng xuất giữa lúc tải thì không ghi lại bản lưu', () async {
    final gate = Completer<void>();
    service.gate = gate.future;
    start(cached: true);
    await pumpEventQueue();

    await container.read(reminderCacheProvider).clear();
    gate.complete();
    await pumpEventQueue();

    expect(await savedIds(), isEmpty);
  });

  test('thêm, sửa, xong, xóa cập nhật cả màn lẫn bản lưu', () async {
    start();
    await pumpEventQueue();

    await notifier().create(
      ReminderDraft(title: 'A', remindAt: testNow.add(const Duration(days: 1))),
    );
    expect(shownIds(), ['moi', 'new-1']);
    expect(await savedIds(), ['moi', 'new-1']);

    await notifier().edit('new-1', {'title': 'B'});
    expect(container.read(remindersProvider).value?.find('new-1')?.title, 'B');

    await notifier().markDone('new-1');
    expect(shownIds(), ['moi']);

    await notifier().remove('moi');
    expect(shownIds(), isEmpty);
    expect(await savedIds(), isEmpty);
  });

  test('sửa lỗi mạng thì ném lỗi, danh sách giữ nguyên', () async {
    start();
    await pumpEventQueue();
    service.failure = ApiException.network;

    await expectLater(notifier().remove('moi'), throwsA(ApiException.network));
    expect(shownIds(), ['moi']);
    expect(await savedIds(), ['moi']);
  });

  test('xóa lịch server không còn thì vẫn bỏ khỏi máy', () async {
    start();
    await pumpEventQueue();
    service.failure = const ApiException(
      message: 'Không tìm thấy lịch nhắc.',
      code: 'REMINDER_NOT_FOUND',
      statusCode: 404,
    );

    await notifier().remove('moi');

    expect(shownIds(), isEmpty);
  });

  test('danh sách tải dở không ghi đè lịch vừa thêm', () async {
    start(cached: true);
    await pumpEventQueue();
    final gate = Completer<void>();
    service.gate = gate.future;
    final refreshing = notifier().refresh();
    await pumpEventQueue();

    service.gate = null;
    await notifier().create(
      ReminderDraft(title: 'A', remindAt: testNow.add(const Duration(days: 1))),
    );
    gate.complete();
    await refreshing;

    expect(shownIds(), ['moi', 'new-1']);
  });
}
