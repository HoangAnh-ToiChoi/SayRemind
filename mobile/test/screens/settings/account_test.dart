import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/constants/routes.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/auth_storage/auth_storage.dart';
import 'package:sayremind/core/notifications/summary_notification_plan.dart';
import 'package:sayremind/router.dart';
import 'package:sayremind/screens/login/login_screen.dart';
import 'package:sayremind/services/api_exception.dart';

import '../../../preview/fake_alarm_gateway.dart';
import '../../../preview/fake_local_notifier.dart';
import '../../../preview/memory_reminder_store.dart';
import '../../../preview/memory_settings_store.dart';
import '../../helpers/fake_auth_storage.dart';
import '../../helpers/fake_google_auth.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  late MemoryAlarmGateway alarms;
  late MemoryReminderStore store;
  late MemorySettingsStore settings;
  late FakeLocalNotifier notifier;
  late FakeAuthStorage storage;
  late FakeAuthService auth;
  late FakeGoogleAuth google;
  late FakeReminderService reminders;

  setUp(() {
    alarms = MemoryAlarmGateway();
    store = MemoryReminderStore();
    settings = MemorySettingsStore();
    notifier = FakeLocalNotifier();
    storage = FakeAuthStorage(
      const AuthTokens(accessToken: 'a', refreshToken: 'r'),
    );
    auth = FakeAuthService();
    google = FakeGoogleAuth();
    reminders = FakeReminderService([
      reminderAt('a', const Duration(hours: 1)),
      reminderAt('b', const Duration(days: 2)),
    ]);
  });

  Future<ProviderContainer> open(WidgetTester tester, {int unsent = 0}) async {
    await storage.saveOwner('user-1');
    final container = testContainer(
      service: reminders,
      store: store,
      settingsStore: settings,
      alarms: alarms,
      notifier: notifier,
      authStorage: storage,
      auth: auth,
      google: google,
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    unawaited(container.read(routerProvider).push(Routes.settings));
    await tester.pumpAndSettle();
    for (var i = 0; i < unsent; i++) {
      await store.addPendingDone('cu-$i');
    }
    // Một chuông đang kêu (không phát sự kiện để màn không chuyển đi)
    alarms.ringing.add(alarms.alarms.keys.first);
    return container;
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> expectUntouched(
    ProviderContainer container, {
    int unsent = 0,
  }) async {
    expect(container.read(authStatusProvider), isNot(AuthStatus.signedOut));
    expect(alarms.alarms, hasLength(2));
    expect(alarms.ringing, hasLength(1));
    expect(await store.readAll(), hasLength(2));
    expect(await store.pendingDone(), hasLength(unsent));
    expect(settings.value, isNotNull);
    expect(notifier.cancels, 0);
    expect(notifier.scheduled.keys.where(isSummaryNotificationId), isNotEmpty);
    expect(await storage.readOwner(), 'user-1');
    expect(google.signOuts, 0);
  }

  Future<void> expectWiped(WidgetTester tester) async {
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(alarms.alarms, isEmpty);
    expect(alarms.ringing, isEmpty);
    expect(await store.readAll(), isEmpty);
    expect(await store.pendingDone(), isEmpty);
    expect(settings.value, isNull);
    expect(notifier.cancels, 1);
    expect(notifier.scheduled, isEmpty);
    expect(await storage.read(), isNull);
    expect(await storage.readOwner(), isNull);
    expect(google.signOuts, 1);
    expect(find.textContaining('Phiên đăng nhập đã hết hạn'), findsNothing);
  }

  group('đăng xuất', () {
    testWidgets('phải xác nhận; Ở lại thì không đụng gì', (tester) async {
      final container = await open(tester);

      await tap(tester, 'Đăng xuất');
      expect(find.text('Đăng xuất?'), findsOneWidget);
      expect(find.textContaining('chưa gửi'), findsNothing);
      expect(auth.calls, isEmpty);
      await tap(tester, 'Ở lại');

      expect(find.byType(Dialog), findsNothing);
      expect(auth.calls, isEmpty);
      await expectUntouched(container);
    });

    testWidgets('xác nhận: báo server, đăng xuất Google, xóa sạch máy', (
      tester,
    ) async {
      await open(tester);

      await tap(tester, 'Đăng xuất');
      await tap(tester, 'Đăng xuất');

      expect(auth.calls, ['logout']);
      await expectWiped(tester);
    });

    testWidgets('còn nút Xong chưa gửi thì nói trước khi đăng xuất', (
      tester,
    ) async {
      final container = await open(tester, unsent: 2);

      await tap(tester, 'Đăng xuất');

      expect(find.textContaining('2 lần bấm Xong chưa gửi'), findsOneWidget);
      await expectUntouched(container, unsent: 2);
    });

    testWidgets('mất mạng và Google lỗi vẫn đăng xuất được', (tester) async {
      auth.failure = ApiException.network;
      google.signOutFailure = Exception('google');
      await open(tester);

      await tap(tester, 'Đăng xuất');
      await tap(tester, 'Đăng xuất');

      await expectWiped(tester);
    });

    testWidgets('đang chạy: khóa nút, bấm dồn chỉ gửi một lần, không đóng '
        'được hộp', (tester) async {
      await open(tester);
      final gate = Completer<void>();
      auth.gate = gate.future;

      await tap(tester, 'Đăng xuất');
      await tester.tap(find.text('Đăng xuất').last);
      await tester.pump();
      await tester.tap(find.text('Đang đăng xuất…'), warnIfMissed: false);
      await tester.tapAt(const Offset(5, 5));
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(Dialog), findsOneWidget);
      expect(auth.calls, ['logout']);
      gate.complete();
      await tester.pumpAndSettle();
      await expectWiped(tester);
    });

    testWidgets('bấm mục Đăng xuất hai lần liền chỉ mở một hộp', (
      tester,
    ) async {
      await open(tester);
      final item = find.text('Đăng xuất');
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();

      await tester.tap(item);
      await tester.tap(item, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
    });
  });

  group('xóa tài khoản', () {
    Future<void> toLastStep(WidgetTester tester) async {
      await tap(tester, 'Xóa tài khoản');
      await tap(tester, 'Tiếp tục');
    }

    FilledButton deleteButton(WidgetTester tester) =>
        tester.widget(find.widgetWithText(FilledButton, 'Xóa vĩnh viễn'));

    testWidgets('hai bước, phải tích ô hiểu rõ mới xóa được', (tester) async {
      final container = await open(tester);

      await tap(tester, 'Xóa tài khoản');
      expect(find.text('Xóa tài khoản?'), findsOneWidget);
      expect(auth.calls, isEmpty);
      await tap(tester, 'Tiếp tục');

      expect(find.text('Xác nhận lần cuối'), findsOneWidget);
      expect(deleteButton(tester).onPressed, isNull);
      expect(auth.calls, isEmpty);
      await tap(tester, 'Giữ lại');

      expect(find.byType(Dialog), findsNothing);
      expect(auth.calls, isEmpty);
      await expectUntouched(container);
    });

    testWidgets('xóa xong: xóa sạch máy và về đăng nhập', (tester) async {
      await open(tester);

      await toLastStep(tester);
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tap(tester, 'Xóa vĩnh viễn');

      expect(auth.calls, ['delete']);
      await expectWiped(tester);
    });

    testWidgets('xóa lỗi: không đụng gì trên máy, báo lỗi, thử lại được', (
      tester,
    ) async {
      final container = await open(tester, unsent: 1);
      auth.failure = ApiException.network;

      await toLastStep(tester);
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tap(tester, 'Xóa vĩnh viễn');

      expect(find.text(ApiException.network.message), findsOneWidget);
      await expectUntouched(container, unsent: 1);
      expect(await storage.read(), isNotNull);

      auth.failure = null;
      await tap(tester, 'Xóa vĩnh viễn');
      await expectWiped(tester);
    });

    // Chỉ kiểm phần màn Cài đặt: lỗi 401 tự nó không xóa gì. Quyết định xóa
    // khi refresh bị từ chối nằm ở deadSessionProvider (pending_cleanup_test)
    testWidgets('lệnh xóa trả 401 và trạng thái chỉ bị đánh dấu hết phiên: '
        'màn Cài đặt không tự xóa máy', (tester) async {
      final container = await open(tester);
      auth.failure = const ApiException(
        message: 'Hết phiên',
        code: 'REFRESH_TOKEN_INVALID',
        statusCode: 401,
      );
      auth.onCall = () =>
          container.read(authStatusProvider.notifier).markSessionExpired();

      await toLastStep(tester);
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tap(tester, 'Xóa vĩnh viễn');

      expect(find.byType(LoginScreen), findsOneWidget);
      await expectUntouched(container);
    });

    testWidgets('đang xóa: bấm dồn chỉ gửi một lần, không đóng được hộp', (
      tester,
    ) async {
      await open(tester);
      final gate = Completer<void>();
      auth.gate = gate.future;
      await toLastStep(tester);
      await tester.tap(find.byType(Checkbox));
      await tester.pump();

      await tester.tap(find.text('Xóa vĩnh viễn'));
      await tester.pump();
      await tester.tap(find.text('Đang xóa…'), warnIfMissed: false);
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(Dialog), findsOneWidget);
      expect(auth.calls, ['delete']);
      gate.complete();
      await tester.pumpAndSettle();
      await expectWiped(tester);
    });
  });
}
