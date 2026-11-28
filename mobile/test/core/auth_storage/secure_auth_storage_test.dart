import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/auth_storage/auth_storage.dart';
import 'package:sayremind/core/auth_storage/secure_auth_storage.dart';

import '../../helpers/fake_auth_storage.dart';

void main() {
  test('lưu, đọc lại và xóa cặp token', () async {
    FlutterSecureStorage.setMockInitialValues({});
    const storage = SecureAuthStorage();

    expect(await storage.read(), isNull);
    await storage.save(const AuthTokens(accessToken: 'a', refreshToken: 'r'));
    final saved = await storage.read();
    expect(saved?.accessToken, 'a');
    expect(saved?.refreshToken, 'r');
    await storage.clear();
    expect(await storage.read(), isNull);
  });

  for (final broken in ['không phải json', '{"accessToken":"a"}', '[1]']) {
    test('dữ liệu hỏng ($broken) coi như chưa đăng nhập', () async {
      FlutterSecureStorage.setMockInitialValues({
        SecureAuthStorage.storageKey: broken,
      });

      expect(await const SecureAuthStorage().read(), isNull);
    });
  }

  test('chủ dữ liệu lưu riêng, xóa token không xóa chủ', () async {
    FlutterSecureStorage.setMockInitialValues({});
    const storage = SecureAuthStorage();

    await storage.saveOwner('u');
    await storage.clear();
    expect(await storage.readOwner(), 'u');
    await storage.clearOwner();
    expect(await storage.readOwner(), isNull);
  });

  test('mất token mà còn chủ dữ liệu là hết phiên', () async {
    final storage = FakeAuthStorage();
    await storage.saveOwner('u');

    expect(await readInitialAuthStatus(storage), AuthStatus.expired);
  });

  test('trạng thái lúc mở app theo token đã lưu', () async {
    const tokens = AuthTokens(accessToken: 'a', refreshToken: 'r');

    expect(
      await readInitialAuthStatus(FakeAuthStorage(tokens)),
      AuthStatus.signedIn,
    );
    expect(
      await readInitialAuthStatus(FakeAuthStorage()),
      AuthStatus.signedOut,
    );
  });
}
