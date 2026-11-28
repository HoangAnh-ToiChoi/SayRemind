import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/constants/routes.dart';
import 'package:sayremind/core/alarm/alarm_prefs.dart';
import 'package:sayremind/core/alarm/alarm_prefs_store.dart';
import 'package:sayremind/core/alarm/alarm_providers.dart';
import 'package:sayremind/core/alarm/alarm_sound_device.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/widgets/skeleton_card.dart';
import 'package:sayremind/router.dart';
import 'package:sayremind/screens/settings/widgets/alarm_prefs_section.dart';

import '../../../preview/fake_alarm_sound_device.dart';
import '../../../preview/memory_alarm_prefs_store.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

class _ScriptedStore implements AlarmPrefsStore {
  Future<AlarmPrefs> Function() onRead = () async => const AlarmPrefs();

  @override
  Future<AlarmPrefs> read() => onRead();

  @override
  Future<void> write(AlarmPrefs prefs) async {}
}

void main() {
  late FakeAlarmSoundDevice device;
  late MemoryAlarmPrefsStore store;

  setUp(() {
    device = FakeAlarmSoundDevice();
    store = MemoryAlarmPrefsStore();
  });

  Future<ProviderContainer> open(WidgetTester tester) async {
    final container = testContainer(
      service: FakeReminderService(),
      soundDevice: device,
      alarmPrefs: store,
    );
    await pumpApp(tester, container, small: true);
    await tester.pumpAndSettle();
    unawaited(container.read(routerProvider).push(Routes.settings));
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('máy mới: chuông mặc định của máy, chuông và rung', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Chuông báo thức'), findsOneWidget);
    expect(find.text('Mặc định của máy'), findsOneWidget);
    expect(find.text('Kiểu báo'), findsOneWidget);
    expect(find.text('Chuông và rung'), findsOneWidget);
  });

  testWidgets('chọn chuông: hiện tên âm vừa chọn', (tester) async {
    await open(tester);

    await tap(tester, 'Chuông báo thức');

    expect(find.text('Rạng đông'), findsOneWidget);
    expect(store.value.sound.title, 'Rạng đông');
  });

  testWidgets('âm không dùng được: về mặc định và báo rõ', (tester) async {
    device.next = () async => throw const AlarmSoundException(unusable: true);
    await open(tester);

    await tap(tester, 'Chuông báo thức');

    expect(find.textContaining('đang dùng chuông mặc định'), findsOneWidget);
    expect(find.text('Mặc định của máy'), findsOneWidget);
  });

  testWidgets('chọn kiểu báo trong hộp giữa màn hình', (tester) async {
    await open(tester);

    await tap(tester, 'Kiểu báo');
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    await tap(tester, 'Chỉ rung');

    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Chỉ rung'), findsOneWidget);
    expect(store.value.style, AlarmStyle.vibrateOnly);
  });

  testWidgets('đóng hộp kiểu báo thì giữ nguyên', (tester) async {
    await open(tester);

    await tap(tester, 'Kiểu báo');
    await tap(tester, 'Đóng');

    expect(store.value.style, AlarmStyle.ringAndVibrate);
  });

  testWidgets('đăng xuất vẫn giữ chuông và kiểu báo của máy', (tester) async {
    store.value = const AlarmPrefs(style: AlarmStyle.ringOnly);
    final container = await open(tester);

    container.read(authStatusProvider.notifier).markSignedOut();
    await tester.pumpAndSettle();

    expect(store.value.style, AlarmStyle.ringOnly);
  });

  testWidgets('đang tải, lỗi có nút thử lại, rồi có dữ liệu', (tester) async {
    final gate = Completer<AlarmPrefs>();
    final scripted = _ScriptedStore()..onRead = () => gate.future;
    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [alarmPrefsStoreProvider.overrideWithValue(scripted)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: AlarmPrefsSection())),
      ),
    );

    expect(find.byType(SkeletonCard), findsOneWidget);
    gate.completeError(StateError('hỏng'));
    await tester.pumpAndSettle();
    expect(find.text('Thử lại'), findsOneWidget);

    scripted.onRead = () async => const AlarmPrefs();
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();

    expect(find.text('Chuông và rung'), findsOneWidget);
  });
}
