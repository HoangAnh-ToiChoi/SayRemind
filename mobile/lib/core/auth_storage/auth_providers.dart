import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_storage.dart';
import 'secure_auth_storage.dart';

/// [signedOut] là người dùng tự đăng xuất (dữ liệu trên máy bị xóa).
/// [expired] là phiên chết: giữ báo thức, bản lưu và hàng chờ.
enum AuthStatus { signedIn, signedOut, expired }

final authStorageProvider = Provider<AuthStorage>(
  (ref) => const SecureAuthStorage(),
);

/// main() đọc token trước khi dựng app rồi ghi đè provider này.
final initialAuthStatusProvider = Provider<AuthStatus>(
  (ref) => AuthStatus.signedOut,
);

final authStatusProvider = NotifierProvider<AuthStatusNotifier, AuthStatus>(
  AuthStatusNotifier.new,
);

class AuthStatusNotifier extends Notifier<AuthStatus> {
  @override
  AuthStatus build() => ref.watch(initialAuthStatusProvider);

  void markSignedIn() => state = AuthStatus.signedIn;

  /// Người dùng tự đăng xuất.
  void markSignedOut() => state = AuthStatus.signedOut;

  void markSessionExpired() {
    // 401 về muộn sau khi đã đăng xuất thì không phải hết phiên
    if (state == AuthStatus.signedIn) state = AuthStatus.expired;
  }
}

Future<AuthStatus> readInitialAuthStatus(AuthStorage storage) async {
  try {
    if (await storage.read() != null) return AuthStatus.signedIn;
    // Đăng xuất thì xóa cả chủ dữ liệu, nên còn chủ nghĩa là phiên đã chết
    final owner = await storage.readOwner();
    return owner == null ? AuthStatus.signedOut : AuthStatus.expired;
  } on PlatformException catch (error) {
    // Kho khóa Android hỏng thì cho đăng nhập lại, không để app đứng màn chờ
    debugPrint('Không đọc được kho token: ${error.code}');
    return AuthStatus.signedOut;
  }
}
