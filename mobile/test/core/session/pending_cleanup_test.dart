// App bị tắt hoặc mất câu trả lời giữa lúc đăng xuất / xóa tài khoản: dữ liệu
// trên máy vẫn phải được xóa.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/scheduled_alarm.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/auth_storage/auth_storage.dart';
import 'package:sayremind/core/auth_storage/secure_auth_storage.dart';
import 'package:sayremind/core/reminders/reminder.dart';
import 'package:sayremind/core/reminders/reminders_provider.dart';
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
      final storage = FakeAuthStorage();
      await storage.savePending(PendingCleanup.deleteAttempt, at: testNow);
      await storage.saveOwner('u');

      expect(
        await readInitialAuthStatus(storage, now: testNow),
        AuthStatus.signedOut,
      );
      expect(storage.pending, PendingCleanup.wipe);
    });

    test('đang xóa tài khoản mà còn token: vẫn đăng nhập, giữ cờ', () async {
      final storage = FakeAuthStorage(tokens);
      await storage.savePending(PendingCleanup.deleteAttempt, at: testNow);

      expect(
        await readInitialAuthStatus(storage, now: testNow),
        AuthStatus.signedIn,
      );
      expect(storage.pending, PendingCleanup.deleteAttempt);
    });

    for (final (name, at) in [
      ('quá 24 giờ', testNow.subtract(const Duration(hours: 25))),
      ('không rõ giờ', null),
    ]) {
      test('cờ chờ xóa $name không còn tính: chỉ là hết phiên', () async {
        final storage = FakeAuthStorage();
        await storage.savePending(PendingCleanup.deleteAttempt, at: at);
        await storage.saveOwner('u');

        expect(
          await readInitialAuthStatus(storage, now: testNow),
          AuthStatus.expired,
        );
      });
    }

    test('giờ gửi lệnh xóa được cất cùng cờ', () async {
      FlutterSecureStorage.setMockInitialValues({});
      const storage = SecureAuthStorage();

      await storage.savePending(PendingCleanup.deleteAttempt, at: testNow);

      expect(await storage.readPending(), PendingCleanup.deleteAttempt);
      expect(await storage.readAttemptAt(), testNow);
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

    test('cờ bị bỏ giữa chừng mà mất câu trả lời: ghi lại kèm giờ', () async {
      auth
        ..failure = ApiException.network
        ..onCall = () => storage.pending = PendingCleanup.none;

      await account().deleteAccount();

      expect(storage.pending, PendingCleanup.deleteAttempt);
      expect(storage.attemptAt, testNow);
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

  group('tài khoản còn sống thì bỏ cờ chờ xóa', () {
    const fresh = {'accessToken': 'new', 'refreshToken': 'r-new'};

    Future<FakeAuthStorage> pendingStorage(PendingCleanup pending) async {
      final storage = FakeAuthStorage(tokens);
      await storage.savePending(pending, at: testNow);
      return storage;
    }

    ApiClient client(FakeAuthStorage storage, FakeHandler handler) => ApiClient(
      storage: storage,
      onSignedOut: () {},
      baseUrl: 'http://test/api',
      adapter: FakeAdapter(handler),
    );

    /// Access cũ hết hạn, refresh được, token mới thì [onFresh] trả lời.
    FakeHandler refreshing(FakeHandler onFresh) => (o) async {
      if (o.path == '/auth/refresh') return ok(fresh);
      if (o.headers['Authorization'] == 'Bearer new') return onFresh(o);
      return apiError(401, 'ACCESS_TOKEN_EXPIRED');
    };

    for (final (before, after) in [
      (PendingCleanup.deleteAttempt, PendingCleanup.none),
      (PendingCleanup.wipe, PendingCleanup.wipe),
    ]) {
      test('refresh thành công: ${before.name} thành ${after.name}', () async {
        final storage = await pendingStorage(before);

        await client(
          storage,
          refreshing((_) async => ok(null)),
        ).get('/reminders');

        expect(storage.pending, after);
      });
    }

    test('refresh lỗi mạng: giữ cờ chờ', () async {
      final storage = await pendingStorage(PendingCleanup.deleteAttempt);
      final api = client(storage, (o) async {
        if (o.path == '/auth/refresh') networkError(o);
        return apiError(401, 'ACCESS_TOKEN_EXPIRED');
      });

      await expectLater(api.get('/reminders'), throwsA(isA<ApiException>()));

      expect(storage.pending, PendingCleanup.deleteAttempt);
    });

    // Lệnh xóa tự nó phải refresh: cờ còn nguyên khi gửi lại, kể cả app bị
    // tắt ngay lúc đó
    test('lệnh xóa tài khoản gửi lại sau refresh vẫn còn cờ chờ', () async {
      final storage = await pendingStorage(PendingCleanup.deleteAttempt);
      PendingCleanup? whileResending;
      final api = client(
        storage,
        refreshing((o) async {
          whileResending = storage.pending;
          networkError(o);
        }),
      );

      await expectLater(api.delete('/auth/me'), throwsA(isA<ApiException>()));

      expect(whileResending, PendingCleanup.deleteAttempt);
      expect(storage.attemptAt, testNow);
    });

    for (final (name, items, expected) in [
      (
        'có lịch',
        [reminderAt('a', const Duration(hours: 1))],
        PendingCleanup.none,
      ),
      // Token còn hạn của tài khoản đã xóa vẫn có thể trả danh sách rỗng
      ('rỗng', const <Reminder>[], PendingCleanup.deleteAttempt),
    ]) {
      test('tải danh sách $name', () async {
        final storage = await pendingStorage(PendingCleanup.deleteAttempt);
        final container = testContainer(
          service: FakeReminderService(items),
          authStorage: storage,
        );
        final alive = container.listen(remindersProvider, (_, _) {});

        await container.read(remindersProvider.future);
        alive.close();

        expect(storage.pending, expected);
      });
    }

    test('tải danh sách không đụng cờ xóa', () async {
      final storage = await pendingStorage(PendingCleanup.wipe);
      final container = testContainer(
        service: FakeReminderService([
          reminderAt('a', const Duration(hours: 1)),
        ]),
        authStorage: storage,
      );
      final alive = container.listen(remindersProvider, (_, _) {});

      await container.read(remindersProvider.future);
      alive.close();

      expect(storage.pending, PendingCleanup.wipe);
    });
  });

  group('refresh trả 401', () {
    Future<(ProviderContainer, FakeAuthStorage, MemoryAlarmGateway)> open(
      WidgetTester tester,
      PendingCleanup pending, {
      Duration age = const Duration(hours: 23),
    }) async {
      final storage = FakeAuthStorage(tokens);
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
      // Đặt cờ sau khi mở app: lần tải danh sách lúc mở sẽ bỏ cờ chờ
      await storage.savePending(pending, at: testNow.subtract(age));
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

    testWidgets('cờ chờ xóa đã quá 24 giờ: chỉ hết phiên, giữ báo thức', (
      tester,
    ) async {
      final (container, storage, alarms) = await open(
        tester,
        PendingCleanup.deleteAttempt,
        age: const Duration(hours: 25),
      );

      await callExpired(tester, container);
      await tester.pumpAndSettle();

      expect(container.read(authStatusProvider), AuthStatus.expired);
      expect(alarms.alarms, hasLength(1));
      expect(await storage.readOwner(), 'u');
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
