import 'dart:async';

import 'package:sayremind/core/google_auth/google_auth_client.dart';
import 'package:sayremind/core/profile/user_profile.dart';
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

  int signOuts = 0;
  Exception? signOutFailure;

  @override
  Future<void> signOut() async {
    signOuts++;
    final error = signOutFailure;
    if (error != null) throw error;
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

  /// Các lệnh `logout`, `delete` đã nhận.
  final List<String> calls = [];

  /// Khác null thì [logout], [deleteAccount] ném lỗi này.
  Exception? failure;

  /// Khác null thì [logout], [deleteAccount] chờ nó xong.
  Future<void>? gate;

  /// Chạy khi có lời gọi, để chen việc khác vào giữa chừng.
  void Function()? onCall;

  @override
  Future<void> logout() => _call('logout');

  @override
  Future<void> deleteAccount() => _call('delete');

  Future<void> _call(String name) async {
    calls.add(name);
    onCall?.call();
    await gate;
    final error = failure;
    if (error != null) throw error;
  }

  @override
  Future<LoginResult> loginWithGoogle(String idToken) async {
    idTokens.add(idToken);
    return (tokens: await result(), userId: userId, profile: profile);
  }

  /// Hồ sơ trả kèm lúc đăng nhập và khi hỏi [me].
  UserProfile? profile;
  int meCalls = 0;

  /// Khác null thì [me] chờ nó xong.
  Future<void>? meGate;

  @override
  Future<UserProfile?> me() async {
    meCalls++;
    await meGate;
    return profile;
  }
}
