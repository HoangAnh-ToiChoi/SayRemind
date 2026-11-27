import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_storage.dart';
import 'secure_auth_storage.dart';

enum AuthStatus { signedIn, signedOut }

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

  void markSignedOut() => state = AuthStatus.signedOut;
}

Future<AuthStatus> readInitialAuthStatus(AuthStorage storage) async {
  try {
    final tokens = await storage.read();
    return tokens == null ? AuthStatus.signedOut : AuthStatus.signedIn;
  } on PlatformException catch (error) {
    // Kho khóa Android hỏng thì cho đăng nhập lại, không để app đứng màn chờ
    debugPrint('Không đọc được kho token: ${error.code}');
    return AuthStatus.signedOut;
  }
}
