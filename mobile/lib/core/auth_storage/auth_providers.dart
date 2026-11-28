import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../clock/clock_providers.dart';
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

/// Server vừa từ chối cả phiên. Đang chờ xóa tài khoản (hoặc đăng xuất) thì
/// đó là đã xóa: coi như đăng xuất để xóa máy, còn lại chỉ là hết phiên.
final deadSessionProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    final storage = ref.read(authStorageProvider);
    final auth = ref.read(authStatusProvider.notifier);
    final now = ref.read(clockProvider)();
    if (await _readPending(storage, now) == PendingCleanup.none) {
      auth.markSessionExpired();
      return;
    }
    try {
      await storage.savePending(PendingCleanup.wipe);
    } on PlatformException catch (error) {
      debugPrint('Không ghi được cờ xóa: ${error.code}');
    }
    auth.markSignedOut();
  };
});

Future<PendingCleanup> _readPending(AuthStorage storage, DateTime now) async {
  try {
    return await activePending(storage, now);
  } on PlatformException catch (error) {
    debugPrint('Không đọc được cờ xóa: ${error.code}');
    return PendingCleanup.none;
  }
}

Future<AuthStatus> readInitialAuthStatus(
  AuthStorage storage, {
  DateTime? now,
}) async {
  try {
    final pending = await activePending(storage, now ?? DateTime.now().toUtc());
    final tokens = await storage.read();
    // Tắt app trước khi xóa xong. Mất token giữa lúc xóa tài khoản cũng vậy
    if (pending == PendingCleanup.wipe ||
        (pending == PendingCleanup.deleteAttempt && tokens == null)) {
      await storage.savePending(PendingCleanup.wipe);
      await storage.clear();
      return AuthStatus.signedOut;
    }
    if (tokens != null) return AuthStatus.signedIn;
    // Đăng xuất thì xóa cả chủ dữ liệu, nên còn chủ nghĩa là phiên đã chết
    final owner = await storage.readOwner();
    return owner == null ? AuthStatus.signedOut : AuthStatus.expired;
  } on PlatformException catch (error) {
    // Kho khóa Android hỏng thì cho đăng nhập lại, không để app đứng màn chờ
    debugPrint('Không đọc được kho token: ${error.code}');
    return AuthStatus.signedOut;
  }
}
