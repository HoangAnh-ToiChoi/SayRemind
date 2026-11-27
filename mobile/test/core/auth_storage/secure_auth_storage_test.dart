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
