import 'package:sayremind/core/auth_storage/auth_storage.dart';

/// Token giả nằm trong bộ nhớ: tải lại trang là mất.
class MemoryAuthStorage implements AuthStorage {
  MemoryAuthStorage({required bool signedIn})
    : _tokens = signedIn
          ? const AuthTokens(
              accessToken: 'preview-access',
              refreshToken: 'preview-refresh',
            )
          : null;

  AuthTokens? _tokens;

  @override
  Future<AuthTokens?> read() async => _tokens;

  @override
  Future<void> save(AuthTokens tokens) async => _tokens = tokens;

  @override
  Future<void> clear() async => _tokens = null;
}
