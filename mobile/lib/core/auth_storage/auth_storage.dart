class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;
}

/// Nơi cất cặp token. Là interface để test thay bằng bản trong bộ nhớ.
abstract interface class AuthStorage {
  Future<AuthTokens?> read();
  Future<void> save(AuthTokens tokens);

  /// Chỉ xóa token; chủ dữ liệu còn lại để biết bản lưu trên máy của ai.
  Future<void> clear();

  /// Id người dùng sở hữu dữ liệu trên máy; null nếu không rõ.
  Future<String?> readOwner();
  Future<void> saveOwner(String userId);
  Future<void> clearOwner();
}
