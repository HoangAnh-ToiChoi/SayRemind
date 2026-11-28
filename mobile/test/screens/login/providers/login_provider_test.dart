import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/google_auth/google_auth_client.dart';
import 'package:sayremind/core/google_auth/google_auth_providers.dart';
import 'package:sayremind/core/local_db/local_db_providers.dart';
import 'package:sayremind/screens/login/providers/login_provider.dart';
import 'package:sayremind/services/api_exception.dart';
import 'package:sayremind/services/auth_service.dart';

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

  setUp(() {
    storage = FakeAuthStorage();
    // Bản lưu còn sót của tài khoản trước
    cache = MemoryReminderStore([reminderAt('cuaNguoiTruoc', Duration.zero)]);
    google = FakeGoogleAuth();
    service = FakeAuthService();
    container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [
        authStorageProvider.overrideWithValue(storage),
        reminderStoreProvider.overrideWithValue(cache),
        googleAuthClientProvider.overrideWithValue(google),
        authServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(container.dispose);
    // Giữ provider tự hủy sống như khi màn đang mở
    container.listen(loginProvider, (_, _) {});
  });

  Future<void> signIn() => container.read(loginProvider.notifier).signIn();

  test('thành công thì lưu token và chuyển sang đã đăng nhập', () async {
    await signIn();

    expect(service.idTokens, ['google-id-token']);
    expect(await cache.readAll(), isEmpty);
    expect(storage.tokens?.accessToken, 'a-1');
    expect(storage.tokens?.refreshToken, 'r-1');
    expect(container.read(authStatusProvider), AuthStatus.signedIn);
    expect(container.read(loginProvider).hasError, isFalse);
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
