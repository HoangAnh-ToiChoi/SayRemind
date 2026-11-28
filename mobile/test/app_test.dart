import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/app.dart';
import 'package:sayremind/core/alarm/alarm_providers.dart';
import 'package:sayremind/core/notifications/notification_providers.dart';
import 'package:sayremind/core/permissions/permissions_provider.dart';
import 'package:sayremind/constants/routes.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/router.dart';
import 'package:sayremind/core/clock/clock_providers.dart';
import 'package:sayremind/core/local_db/local_db_providers.dart';
import 'package:sayremind/screens/reminders/reminders_screen.dart';
import 'package:sayremind/services/reminder_service.dart';

import '../preview/fake_alarm_gateway.dart';
import '../preview/fake_local_notifier.dart';
import '../preview/fake_permissions.dart';
import '../preview/memory_profile_store.dart';
import 'helpers/fake_google_auth.dart';

import 'package:sayremind/core/profile/profile_providers.dart';
import 'package:sayremind/services/auth_service.dart';

import '../preview/memory_reminder_store.dart';
import '../preview/memory_settings_store.dart';
import 'helpers/fake_settings_service.dart';

import 'package:sayremind/core/settings/settings_providers.dart';
import 'package:sayremind/services/settings_service.dart';

import 'helpers/fake_reminder_service.dart';

import 'package:sayremind/screens/login/login_screen.dart';

void main() {
  Future<ProviderContainer> pumpApp(
    WidgetTester tester,
    AuthStatus status,
  ) async {
    final container = ProviderContainer(
      overrides: [
        initialAuthStatusProvider.overrideWithValue(status),
        reminderStoreProvider.overrideWithValue(MemoryReminderStore()),
        reminderServiceProvider.overrideWithValue(FakeReminderService()),
        alarmGatewayProvider.overrideWithValue(MemoryAlarmGateway()),
        localNotifierProvider.overrideWithValue(FakeLocalNotifier()),
        settingsServiceProvider.overrideWithValue(FakeSettingsService()),
        settingsStoreProvider.overrideWithValue(MemorySettingsStore()),
        guideStoreProvider.overrideWithValue(MemoryGuideStore(seen: true)),
        nowProvider.overrideWithBuild((ref, notifier) => testNow),
        profileStoreProvider.overrideWithValue(MemoryProfileStore()),
        authServiceProvider.overrideWithValue(FakeAuthService()),
        permissionGatewayProvider.overrideWithValue(FakePermissionGateway()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SayRemindApp(),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('chưa đăng nhập mở màn đăng nhập, tiếng Việt', (tester) async {
    await pumpApp(tester, AuthStatus.signedOut);

    expect(find.byType(LoginScreen), findsOneWidget);
    final context = tester.element(find.byType(LoginScreen));
    expect(Localizations.localeOf(context), const Locale('vi'));
    // go_router phải nhận ra MaterialApp thì mới có chuyển trang kiểu Material
    expect(ModalRoute.of(context)?.settings, isA<MaterialPage<void>>());
  });

  testWidgets('hết phiên thì tự quay về màn đăng nhập', (tester) async {
    final container = await pumpApp(tester, AuthStatus.signedIn);
    expect(find.byType(RemindersScreen), findsOneWidget);

    container.read(authStatusProvider.notifier).markSignedOut();
    await tester.pumpAndSettle();

    expect(find.byType(RemindersScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('/reminder/new không bị hiểu là lịch có id "new"', (
    tester,
  ) async {
    final container = await pumpApp(tester, AuthStatus.signedIn);

    container.read(routerProvider).go(Routes.reminderNew);
    await tester.pumpAndSettle();

    expect(find.text('Thêm lịch'), findsOneWidget);
  });
}
