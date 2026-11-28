import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/auth_storage/auth_storage.dart';
import '../core/profile/user_profile.dart';
import 'api_client.dart';
import 'api_exception.dart';

final authServiceProvider = Provider<AuthService>(
  (ref) => ApiAuthService(ref.watch(apiClientProvider)),
);

/// Cặp token, id và hồ sơ người dùng vừa đăng nhập.
typedef LoginResult = ({
  AuthTokens tokens,
  String userId,
  UserProfile? profile,
});

abstract interface class AuthService {
  /// Đổi idToken Google lấy cặp token của backend.
  Future<LoginResult> loginWithGoogle(String idToken);

  /// Hồ sơ của phiên đang dùng.
  Future<UserProfile?> me();

  /// Hủy phiên hiện tại ở server.
  Future<void> logout();

  /// Xóa tài khoản và toàn bộ dữ liệu ở server.
  Future<void> deleteAccount();
}

class ApiAuthService implements AuthService {
  ApiAuthService(this._client);

  final ApiClient _client;

  @override
  Future<UserProfile?> me() async =>
      UserProfile.fromJson(await _client.get('/auth/me'));

  @override
  Future<void> logout() async {
    await _client.post('/auth/logout');
  }

  @override
  Future<void> deleteAccount() async {
    await _client.delete('/auth/me');
  }

  @override
  Future<LoginResult> loginWithGoogle(String idToken) async {
    final data = await _client.post('/auth/google', body: {'idToken': idToken});
    if (data case {
      'accessToken': final String access,
      'refreshToken': final String refresh,
      'user': final Map<Object?, Object?> user,
    }) {
      if (user case {'id': final String userId}) {
        final tokens = AuthTokens(accessToken: access, refreshToken: refresh);
        final profile = UserProfile.fromJson(user);
        return (tokens: tokens, userId: userId, profile: profile);
      }
    }
    throw ApiException.invalidResponse;
  }
}
