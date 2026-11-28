import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/core/reminders/reminders_provider.dart';
import 'package:sayremind/screens/login/login_screen.dart';
import 'package:sayremind/services/api_exception.dart';

import '../../../preview/fake_alarm_gateway.dart';
import '../../../preview/fake_local_notifier.dart';
import '../../../preview/memory_reminder_store.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

const expiredText = 'Phiên đăng nhập đã hết hạn';

void main() {
  late MemoryAlarmGateway alarms;
  late MemoryReminderStore store;
  late FakeLocalNotifier notifier;
  late FakeReminderService service;

  Future<ProviderContainer> open(WidgetTester tester) async {
    alarms = MemoryAlarmGateway();
    store = MemoryReminderStore();
    notifier = FakeLocalNotifier();
    service = FakeReminderService([
      reminderAt('a', const Duration(hours: 1), repeat: Repeat.daily),
      reminderAt('b', const Duration(hours: 2)),
    ]);
    final container = testContainer(
      service: service,
      store: store,
      alarms: alarms,
      notifier: notifier,
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    expect(alarms.alarms, hasLength(2));
    await store.addPendingDone('cu');
    return container;
  }

  testWidgets('hết phiên: giữ báo thức, bản lưu, hàng chờ và báo rõ', (
    tester,
  ) async {
    final container = await open(tester);

    container.read(authStatusProvider.notifier).markSessionExpired();
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.textContaining(expiredText), findsOneWidget);
    expect(find.textContaining('Báo thức đã đặt vẫn kêu'), findsOneWidget);
    expect(alarms.alarms, hasLength(2));
    expect(await store.readAll(), hasLength(2));
    expect(await store.pendingDone(), ['cu']);
    expect(notifier.cancels, 0);
  });

  testWidgets('đăng xuất: xóa báo thức, bản lưu, hàng chờ, thông báo', (
    tester,
  ) async {
    final container = await open(tester);

    container.read(authStatusProvider.notifier).markSignedOut();
    await tester.pumpAndSettle();

    expect(find.textContaining(expiredText), findsNothing);
    expect(alarms.alarms, isEmpty);
    expect(await store.readAll(), isEmpty);
    expect(await store.pendingDone(), isEmpty);
    expect(notifier.cancels, 1);
    expect(await container.read(authStorageProvider).readOwner(), isNull);
  });

  testWidgets('hết phiên giữa lúc bấm Xong: không hủy báo thức còn lại', (
    tester,
  ) async {
    final container = await open(tester);
    service.failure = const ApiException(
      message: 'Hết phiên',
      code: 'REFRESH_TOKEN_INVALID',
      statusCode: 401,
    );
    service.onCall = () =>
        container.read(authStatusProvider.notifier).markSessionExpired();

    final notifier = container.read(remindersProvider.notifier);
    await notifier.markDone('b');
    await tester.pumpAndSettle();

    expect(alarms.alarms, hasLength(2));
  });

  test('phiên đã đăng xuất hẳn thì 401 về muộn không đổi thành hết hạn', () {
    final container = testContainer(
      service: FakeReminderService(),
      status: AuthStatus.signedOut,
    );

    container.read(authStatusProvider.notifier).markSessionExpired();

    expect(container.read(authStatusProvider), AuthStatus.signedOut);
  });
}
