import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/alarm_providers.dart';
import 'package:sayremind/core/alarm/scheduled_alarm.dart';
import 'package:sayremind/core/notifications/notification_providers.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/google_auth/google_auth_client.dart';
import 'package:sayremind/core/google_auth/google_auth_providers.dart';
import 'package:sayremind/core/local_db/local_db_providers.dart';
import 'package:sayremind/screens/login/providers/login_provider.dart';
import 'package:sayremind/services/api_exception.dart';
import 'package:sayremind/services/auth_service.dart';

import '../../../../preview/fake_alarm_gateway.dart';
import '../../../../preview/fake_local_notifier.dart';
import '../../../../preview/memory_reminder_store.dart';
import '../../../helpers/fake_auth_storage.dart';
import '../../../helpers/fake_google_auth.dart';
import '../../../helpers/fake_reminder_service.dart';

void main() {
  late FakeAuthStorage storage;
  late MemoryReminderStore cache;
  late FakeGoogleAuth google;
  late FakeAuthService service;
  late ProviderContainer container;
  late MemoryAlarmGateway alarms;
  late FakeLocalNotifier notifier;
  final ownerAlarm = ScheduledAlarm.forReminder(
    reminderAt('cuaNguoiTruoc', const Duration(hours: 1)),
    id: 1,
    at: testNow.add(const Duration(hours: 1)),
  );

  setUp(() {
    storage = FakeAuthStorage();
    // Bản lưu còn sót của tài khoản trước
    cache = MemoryReminderStore([reminderAt('cuaNguoiTruoc', Duration.zero)]);
    google = FakeGoogleAuth();
    service = FakeAuthService();
    alarms = MemoryAlarmGateway();
    notifier = FakeLocalNotifier();
    container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [
        authStorageProvider.overrideWithValue(storage),
        reminderStoreProvider.overrideWithValue(cache),
        googleAuthClientProvider.overrideWithValue(google),
        authServiceProvider.overrideWithValue(service),
        alarmGatewayProvider.overrideWithValue(alarms),
        localNotifierProvider.overrideWithValue(notifier),
      ],
    );
    addTearDown(container.dispose);
    // Giữ provider tự hủy sống như khi màn đang mở
    container.listen(loginProvider, (_, _) {});
  });

  Future<void> signIn() => container.read(loginProvider.notifier).signIn();

  test('không rõ chủ của dữ liệu cũ thì xóa; thành công thì lưu token và chuyển sang đã đăng nhập', () async {
    await signIn();

    expect(service.idTokens, ['google-id-token']);
    expect(await cache.readAll(), isEmpty);
    expect(await storage.readOwner(), 'user-1');
    expect(storage.tokens?.accessToken, 'a-1');
    expect(storage.tokens?.refreshToken, 'r-1');
    expect(container.read(authStatusProvider), AuthStatus.signedIn);
    expect(container.read(loginProvider).hasError, isFalse);
  });

  test('đúng chủ cũ đăng nhập lại: giữ bản lưu, hàng chờ, báo thức', () async {
    await storage.saveOwner('user-1');
    await cache.addPendingDone('xong-luc-het-phien');
    alarms.alarms[1] = ownerAlarm;

    await signIn();

    expect(await cache.readAll(), hasLength(1));
    expect(await cache.pendingDone(), ['xong-luc-het-phien']);
    expect(alarms.alarms, hasLength(1));
    expect(notifier.cancels, 0);
  });

  test('người khác đăng nhập: xóa hết rồi ghi chủ mới', () async {
    await storage.saveOwner('nguoi-truoc');
    await cache.addPendingDone('cua-nguoi-truoc');
    alarms.alarms[1] = ownerAlarm;

    await signIn();

    expect(await cache.readAll(), isEmpty);
    expect(await cache.pendingDone(), isEmpty);
    expect(alarms.alarms, isEmpty);
    expect(notifier.cancels, 1);
    expect(await storage.readOwner(), 'user-1');
  });

  test('người dùng hủy thì không báo lỗi, không gọi server', () async {
    google.result = () async => null;

    await signIn();

    expect(container.read(loginProvider).hasError, isFalse);
    expect(container.read(loginProvider).isLoading, isFalse);
    expect(service.idTokens, isEmpty);
    expect(container.read(authStatusProvider), AuthStatus.signedOut);
  });

  test('mất mạng thì báo lỗi, bấm lại thì đăng nhập được', () async {
    final succeed = service.result;
    service.result = () async => throw ApiException.network;

    await signIn();

    expect(container.read(loginProvider).error, ApiException.network);
    expect(storage.tokens, isNull);
    expect(container.read(authStatusProvider), AuthStatus.signedOut);

    service.result = succeed;
    await signIn();

    expect(container.read(loginProvider).hasError, isFalse);
    expect(container.read(authStatusProvider), AuthStatus.signedIn);
  });

  test('Google lỗi thì báo lỗi', () async {
    google.result = () async => throw const GoogleAuthException('hỏng');

    await signIn();

    expect(container.read(loginProvider).error, isA<GoogleAuthException>());
  });

  test('bấm hai lần liền chỉ chạy một lượt', () async {
    final gate = Completer<String?>();
    google.result = () => gate.future;

    final first = signIn();
    final second = signIn();
    expect(container.read(loginProvider).isLoading, isTrue);
    gate.complete(null);
    await Future.wait([first, second]);

    expect(google.calls, 1);
  });
}
