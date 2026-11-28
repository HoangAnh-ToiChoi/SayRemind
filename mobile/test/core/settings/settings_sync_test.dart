import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/local_db/local_db_providers.dart';
import 'package:sayremind/core/settings/settings_providers.dart';
import 'package:sayremind/services/api_exception.dart';

import '../../../preview/fake_local_notifier.dart';
import '../../../preview/memory_settings_store.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/fake_settings_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeSettingsService service;
  late MemorySettingsStore store;
  late FakeLocalNotifier notifier;

  setUp(() {
    service = FakeSettingsService();
    store = MemorySettingsStore();
    notifier = FakeLocalNotifier();
  });

  ({SettingsSync sync, Future<void> Function() wipeCache}) build() {
    final container = testContainer(
      service: FakeReminderService(),
      settings: service,
      settingsStore: store,
      notifier: notifier,
    );
    return (
      sync: container.read(settingsSyncProvider),
      wipeCache: container.read(reminderCacheProvider).clear,
    );
  }

  test('múi giờ khớp: chỉ đọc, lưu lại và đặt thông báo', () async {
    final settings = await build().sync.load();
    await pumpEventQueue();

    expect(service.calls, ['get']);
    expect(store.value, settings);
    expect(notifier.scheduled, isNotEmpty);
  });

  test('múi giờ khác máy: gửi múi giờ máy lên server', () async {
    service.value = sampleUserSettings.copyWith(timezone: 'Europe/Paris');

    final settings = await build().sync.load();

    expect(service.changes, [
      {'timezone': 'Asia/Ho_Chi_Minh'},
    ]);
    expect(settings.timezone, 'Asia/Ho_Chi_Minh');
  });

  test('gửi múi giờ lỗi: vẫn trả cài đặt, còn lệch để gửi lại sau', () async {
    service
      ..value = sampleUserSettings.copyWith(timezone: 'Europe/Paris')
      ..updateFailure = ApiException.network;

    final settings = await build().sync.load();

    expect(settings.timezone, 'Europe/Paris');
    expect(store.value, settings);
  });

  test('đọc lỗi thì ném ra, không ghi gì', () async {
    service.failure = ApiException.network;

    await expectLater(build().sync.load(), throwsA(isA<ApiException>()));
    expect(store.value, isNull);
  });

  test('phản hồi đọc về sau lần lưu không đè cài đặt mới', () async {
    final gate = Completer<void>();
    final subject = build().sync;
    service.gate = gate.future;
    final loading = subject.load();
    service.gate = null;
    await subject.save({'summary_enabled': false});

    gate.complete();
    await loading;

    expect(store.value?.summaryEnabled, isFalse);
  });

  test('xóa dữ liệu giữa chừng: không ghi lại, không đặt thông báo', () async {
    final gate = Completer<void>();
    service.gate = gate.future;
    final subject = build();
    final loading = subject.sync.load();

    await subject.wipeCache();
    gate.complete();
    await loading;
    await pumpEventQueue();

    expect(store.value, isNull);
    expect(notifier.scheduled, isEmpty);
  });
}
