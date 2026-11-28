import 'dart:async';

import 'package:sayremind/core/google_auth/google_auth_client.dart';
import 'package:sayremind/services/auth_service.dart';
import 'package:sayremind/core/auth_storage/auth_storage.dart';

/// Mỗi lần gọi chạy [result]: trả idToken, null (hủy) hoặc ném lỗi.
class FakeGoogleAuth implements GoogleAuthClient {
  FakeGoogleAuth([Future<String?> Function()? result])
    : result = result ?? (() async => 'google-id-token');

  Future<String?> Function() result;
  int calls = 0;

  @override
  Future<String?> requestIdToken() {
    calls++;
    return result();
  }
}

class FakeAuthService implements AuthService {
  FakeAuthService([Future<AuthTokens> Function()? result])
    : result =
          result ??
          (() async =>
              const AuthTokens(accessToken: 'a-1', refreshToken: 'r-1'));

  Future<AuthTokens> Function() result;
  String userId = 'user-1';
  final List<String> idTokens = [];

  @override
  Future<LoginResult> loginWithGoogle(String idToken) async {
    idTokens.add(idToken);
    return (tokens: await result(), userId: userId);
  }
}
