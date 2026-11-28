import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/constants/routes.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/notifications/summary_notification_scheduler.dart';
import 'package:sayremind/router.dart';
import 'package:sayremind/screens/login/login_screen.dart';
import 'package:sayremind/screens/reminders/reminders_screen.dart';
import 'package:sayremind/screens/settings/settings_screen.dart';

import '../../../preview/fake_local_notifier.dart';
import '../../../preview/fake_speaker.dart';
import '../../../preview/memory_reminder_store.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  final dentist = reminderAt('a', const Duration(hours: 3), title: 'Nha sĩ');
  late FakeSpeaker speaker;
  late FakeLocalNotifier notifier;

  setUp(() {
    speaker = FakeSpeaker();
    notifier = FakeLocalNotifier();
  });

  Future<ProviderContainer> open(
    WidgetTester tester, {
    AuthStatus status = AuthStatus.signedIn,
  }) async {
    final container = testContainer(
      service: FakeReminderService([dentist]),
      store: MemoryReminderStore([dentist]),
      speaker: speaker,
      notifier: notifier,
      status: status,
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    return container;
  }

  // Thông báo buổi sáng chỉ để nhắc: chạm vào là về màn danh sách
  testWidgets('chạm thông báo lúc đang ở màn khác: về trang chủ, không '
      'đọc to', (tester) async {
    final container = await open(tester);
    unawaited(container.read(routerProvider).push(Routes.settings));
    await tester.pumpAndSettle();

    notifier.tap(summaryPayload);
    await tester.pumpAndSettle();

    expect(find.byType(RemindersScreen), findsOneWidget);
    expect(find.byType(SettingsScreen, skipOffstage: false), findsNothing);
    expect(speaker.spoken, isEmpty);
  });

  testWidgets('chạm thông báo lúc đang ở trang chủ, kể cả hai lần: vẫn một '
      'trang chủ', (tester) async {
    final container = await open(tester);

    notifier.tap(summaryPayload);
    notifier.tap(summaryPayload);
    await tester.pumpAndSettle();

    expect(find.byType(RemindersScreen, skipOffstage: false), findsOneWidget);
    expect(container.read(routerProvider).canPop(), isFalse);
  });

  testWidgets('thông báo lạ: ở yên màn đang xem', (tester) async {
    final container = await open(tester);
    unawaited(container.read(routerProvider).push(Routes.settings));
    await tester.pumpAndSettle();

    notifier.tap('khac');
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('chưa đăng nhập: chạm thông báo không đi đâu cả', (tester) async {
    await open(tester, status: AuthStatus.signedOut);

    notifier.tap(summaryPayload);
    notifier.tap('khac');
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(RemindersScreen, skipOffstage: false), findsNothing);
  });
}
