import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'google_auth_client.dart';

/// Web client ID, đổi bằng `--dart-define=GOOGLE_SERVER_CLIENT_ID=...`.
const googleServerClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

const _failed = GoogleAuthException('Không đăng nhập được bằng Google.');

class GoogleSignInClient implements GoogleAuthClient {
  GoogleSignInClient({this.serverClientId = googleServerClientId});

  final String serverClientId;

  // Plugin yêu cầu initialize đúng một lần trước mọi lời gọi khác
  Future<void>? _initialized;

  @override
  Future<String?> requestIdToken() async {
    // Thiếu client ID thì idToken không có, báo rõ thay vì lỗi khó hiểu
    if (serverClientId.isEmpty) {
      throw const GoogleAuthException(
        'Bản cài này chưa cấu hình đăng nhập Google.',
      );
    }
    try {
      await _initialize();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw _failed;
      return idToken;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      debugPrint('Google Sign-In lỗi: ${error.code.name}');
      throw _failed;
    }
  }

  @override
  Future<void> signOut() async {
    // Chưa cấu hình thì chưa từng đăng nhập Google được
    if (serverClientId.isEmpty) return;
    try {
      await _initialize();
      await GoogleSignIn.instance.signOut();
    } on GoogleSignInException catch (error) {
      debugPrint('Google đăng xuất lỗi: ${error.code.name}');
      throw const GoogleAuthException('Không đăng xuất được Google.');
    }
  }

  Future<void> _initialize() async {
    try {
      await (_initialized ??= GoogleSignIn.instance.initialize(
        serverClientId: serverClientId,
      ));
    } on Exception {
      // Cho lần bấm sau khởi tạo lại
      _initialized = null;
      rethrow;
    }
  }
}
