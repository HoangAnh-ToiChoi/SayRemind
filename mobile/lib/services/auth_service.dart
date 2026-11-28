import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/auth_storage/auth_storage.dart';
import 'api_client.dart';
import 'api_exception.dart';

final authServiceProvider = Provider<AuthService>(
  (ref) => ApiAuthService(ref.watch(apiClientProvider)),
);

abstract interface class AuthService {
  /// Đổi idToken Google lấy cặp token của backend.
  Future<AuthTokens> loginWithGoogle(String idToken);
}

class ApiAuthService implements AuthService {
  ApiAuthService(this._client);

  final ApiClient _client;

  @override
  Future<AuthTokens> loginWithGoogle(String idToken) async {
    final data = await _client.post('/auth/google', body: {'idToken': idToken});
    if (data case {
      'accessToken': final String access,
      'refreshToken': final String refresh,
    }) {
      return AuthTokens(accessToken: access, refreshToken: refresh);
    }
    throw ApiException.invalidResponse;
  }
}
