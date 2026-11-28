// App bị tắt hoặc mất câu trả lời giữa lúc đăng xuất / xóa tài khoản: dữ liệu
// trên máy vẫn phải được xóa.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/scheduled_alarm.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/auth_storage/auth_storage.dart';
import 'package:sayremind/core/auth_storage/secure_auth_storage.dart';
import 'package:sayremind/screens/login/login_screen.dart';
import 'package:sayremind/screens/login/providers/login_provider.dart';
import 'package:sayremind/screens/settings/providers/account_provider.dart';
import 'package:sayremind/services/api_client.dart';
import 'package:sayremind/services/api_exception.dart';

import '../../../preview/fake_alarm_gateway.dart';
import '../../../preview/fake_local_notifier.dart';
import '../../../preview/memory_reminder_store.dart';
import '../../helpers/fake_adapter.dart';
import '../../helpers/fake_auth_storage.dart';
import '../../helpers/fake_google_auth.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

const tokens = AuthTokens(accessToken: 'a', refreshToken: 'r');

/// Ghi lại cờ đang có vào lúc token bị xóa.
class _RecordingStorage extends FakeAuthStorage {
  _RecordingStorage() : super(tokens);

  final List<PendingCleanup> atClear = [];

  @override
  Future<void> clear() {
    atClear.add(pending);
    return super.clear();
  }
}

void main() {
  group('mở app', () {
    test('còn cờ xóa: coi là đã đăng xuất và bỏ token còn sót', () async {
      final storage = FakeAuthStorage(tokens)..pending = PendingCleanup.wipe;
      await storage.saveOwner('u');

      expect(await readInitialAuthStatus(storage), AuthStatus.signedOut);
      expect(storage.tokens, isNull);
      expect(storage.pending, PendingCleanup.wipe);
    });

    test('đang xóa tài khoản mà token đã mất: xóa máy', () async {
      final storage = FakeAuthStorage()..pending = PendingCleanup.deleteAttempt;
      await storage.saveOwner('u');

      expect(await readInitialAuthStatus(storage), AuthStatus.signedOut);
      expect(storage.pending, PendingCleanup.wipe);
    });

    test('đang xóa tài khoản mà còn token: vẫn đăng nhập, giữ cờ', () async {
      final storage = FakeAuthStorage(tokens)
        ..pending = PendingCleanup.deleteAttempt;

      expect(await readInitialAuthStatus(storage), AuthStatus.signedIn);
      expect(storage.pending, PendingCleanup.deleteAttempt);
    });

    test('cờ được cất trong kho an toàn', () async {
      FlutterSecureStorage.setMockInitialValues({});
      const storage = SecureAuthStorage();

      expect(await storage.readPending(), PendingCleanup.none);
      await storage.savePending(PendingCleanup.wipe);
      await storage.clear();
      expect(await storage.readPending(), PendingCleanup.wipe);
      await storage.savePending(PendingCleanup.none);
      expect(await storage.readPending(), PendingCleanup.none);
    });

    testWidgets('xóa nốt dữ liệu và không báo lỡ hẹn của người cũ', (
      tester,
    ) async {
      final old = reminderAt('a', const Duration(hours: -2));
      final alarms = MemoryAlarmGateway([
        ScheduledAlarm.forReminder(old, id: 1, at: old.remindAt),
      ]);
      final store = MemoryReminderStore([old]);
      final notifier = FakeLocalNotifier();
      final storage = FakeAuthStorage()..pending = PendingCleanup.wipe;
      await storage.saveOwner('u');

      await pumpApp(
        tester,
        testContainer(
          service: FakeReminderService(),
          status: AuthStatus.signedOut,
          alarms: alarms,
          store: store,
          notifier: notifier,
          authStorage: storage,
        ),
      );
      await tester.pumpAndSettle();

      expect(alarms.alarms, isEmpty);
      expect(await store.readAll(), isEmpty);
      expect(notifier.cancels, 1);
      expect(notifier.shown, isEmpty);
      expect(await storage.readOwner(), isNull);
      expect(storage.pending, PendingCleanup.none);
    });
  });

  group('đăng xuất và xóa tài khoản', () {
    late _RecordingStorage storage;
    late FakeAuthService auth;
    late ProviderContainer container;

    setUp(() {
      storage = _RecordingStorage();
      auth = FakeAuthService();
      container = testContainer(
        service: FakeReminderService(),
        authStorage: storage,
        auth: auth,
      );
    });

    AccountActions account() => container.read(accountProvider);

    test('đăng xuất ghi cờ xóa trước khi bỏ token', () async {
      await account().logout();

      expect(storage.atClear, [PendingCleanup.wipe]);
    });

    test('xóa được tài khoản ghi cờ xóa trước khi bỏ token', () async {
      await account().deleteAccount();

      expect(storage.atClear, [PendingCleanup.wipe]);
    });

    test('đang gửi lệnh xóa đã có cờ chờ', () async {
      PendingCleanup? during;
      auth.onCall = () => during = storage.pending;

      await account().deleteAccount();

      expect(during, PendingCleanup.deleteAttempt);
    });

    test('mất câu trả lời: giữ cờ chờ', () async {
      auth.failure = ApiException.network;

      await account().deleteAccount();

      expect(storage.pending, PendingCleanup.deleteAttempt);
    });

    for (final status in [400, 429, 500]) {
      test('server báo lỗi $status: bỏ cờ chờ', () async {
        auth.failure = ApiException(
          message: 'm',
          code: 'X',
          statusCode: status,
        );

        await account().deleteAccount();

        expect(storage.pending, PendingCleanup.none);
      });
    }

    test('đăng nhập lại đúng tài khoản thì bỏ cờ chờ cũ', () async {
      await storage.saveOwner('user-1');
      storage.pending = PendingCleanup.deleteAttempt;
      final login = container.listen(loginProvider, (_, _) {});

      await container.read(loginProvider.notifier).signIn();
      login.close();

      expect(storage.pending, PendingCleanup.none);
    });
  });

  group('refresh trả 401', () {
    Future<(ProviderContainer, FakeAuthStorage, MemoryAlarmGateway)> open(
      WidgetTester tester,
      PendingCleanup pending,
    ) async {
      final storage = FakeAuthStorage(tokens)..pending = pending;
      await storage.saveOwner('u');
      final alarms = MemoryAlarmGateway();
      final container = testContainer(
        service: FakeReminderService([
          reminderAt('a', const Duration(hours: 1)),
        ]),
        authStorage: storage,
        alarms: alarms,
      );
      await pumpApp(tester, container);
      await tester.pumpAndSettle();
      expect(alarms.alarms, hasLength(1));
      return (container, storage, alarms);
    }

    // Đi qua ApiClient thật của app, chỉ thay đường mạng
    // Không dùng runAsync: việc xóa máy nối vào hàng đợi tạo trong giờ giả
    Future<void> callExpired(
      WidgetTester tester,
      ProviderContainer container,
    ) async {
      final adapter = FakeAdapter(
        (o) async => o.path == '/auth/refresh'
            ? apiError(401, 'REFRESH_TOKEN_INVALID')
            : apiError(401, 'ACCESS_TOKEN_EXPIRED'),
      );
      final client = ApiClient(
        storage: container.read(authStorageProvider),
        onSignedOut: container.read(deadSessionProvider),
        baseUrl: 'http://test/api',
        adapter: adapter,
      );
      final failed = expectLater(
        client.delete('/auth/me'),
        throwsA(isA<ApiException>()),
      );
      await tester.pumpAndSettle();
      await failed;
    }

    testWidgets('đang chờ xóa tài khoản: xóa sạch máy', (tester) async {
      final (container, storage, alarms) = await open(
        tester,
        PendingCleanup.deleteAttempt,
      );

      await callExpired(tester, container);
      await tester.pumpAndSettle();

      expect(container.read(authStatusProvider), AuthStatus.signedOut);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(alarms.alarms, isEmpty);
      expect(await storage.readOwner(), isNull);
      expect(storage.pending, PendingCleanup.none);
    });

    testWidgets('không chờ gì: chỉ hết phiên, giữ báo thức', (tester) async {
      final (container, storage, alarms) = await open(
        tester,
        PendingCleanup.none,
      );

      await callExpired(tester, container);
      await tester.pumpAndSettle();

      expect(container.read(authStatusProvider), AuthStatus.expired);
      expect(alarms.alarms, hasLength(1));
      expect(await storage.readOwner(), 'u');
    });
  });
}
