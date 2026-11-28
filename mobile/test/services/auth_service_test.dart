import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/services/api_client.dart';
import 'package:sayremind/services/api_exception.dart';
import 'package:sayremind/services/auth_service.dart';

import '../helpers/fake_adapter.dart';
import '../helpers/fake_auth_storage.dart';

void main() {
  AuthService build(FakeAdapter adapter) => ApiAuthService(
    ApiClient(
      storage: FakeAuthStorage(),
      onSignedOut: () {},
      baseUrl: 'http://test/api',
      adapter: adapter,
    ),
  );

  test('gửi idToken tới /auth/google và trả cặp token', () async {
    final adapter = FakeAdapter(
      (_) async => ok({
        'accessToken': 'a',
        'refreshToken': 'r',
        'user': {
          'id': 'u',
          'email': 'an@example.com',
          'full_name': 'An',
          'avatar_url': 'http://example.com/khong-an-toan.png',
        },
      }),
    );

    final result = await build(adapter).loginWithGoogle('id-token');

    expect(adapter.requests.single.path, '/auth/google');
    expect(adapter.requests.single.body, {'idToken': 'id-token'});
    expect(result.tokens.accessToken, 'a');
    expect(result.tokens.refreshToken, 'r');
    expect(result.userId, 'u');
    expect(result.profile?.fullName, 'An');
    expect(result.profile?.email, 'an@example.com');
    // Ảnh không phải https bị bỏ
    expect(result.profile?.avatarUrl, isNull);
  });

  test('me gọi /auth/me và đọc hồ sơ', () async {
    final adapter = FakeAdapter(
      (_) async => ok({'id': 'u', 'full_name': 'An', 'avatar_url': null}),
    );

    final profile = await build(adapter).me();

    expect(adapter.requests.single.path, '/auth/me');
    expect(profile?.fullName, 'An');
  });

  test('phản hồi thiếu token thành INVALID_RESPONSE', () async {
    final adapter = FakeAdapter((_) async => ok({'accessToken': 'a'}));

    await expectLater(
      build(adapter).loginWithGoogle('id-token'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.code,
          'code',
          ApiException.invalidResponseCode,
        ),
      ),
    );
  });

  test('đăng xuất và xóa tài khoản gọi đúng đường dẫn', () async {
    final adapter = FakeAdapter((_) async => jsonBody(200, {'success': true}));

    await build(adapter).logout();
    await build(adapter).deleteAccount();

    expect(adapter.requests.map((r) => r.path), ['/auth/logout', '/auth/me']);
  });

  test('xóa tài khoản lỗi thì ném ApiException', () async {
    final adapter = FakeAdapter(
      (_) async => apiError(500, 'INTERNAL_SERVER_ERROR', code: 500),
    );

    await expectLater(
      build(adapter).deleteAccount(),
      throwsA(isA<ApiException>()),
    );
  });
}
