/// Lấy idToken Google. Là interface để test và bản xem thử thay bằng bản giả.
abstract interface class GoogleAuthClient {
  /// Trả null khi người dùng tự hủy; lỗi thật ném [GoogleAuthException].
  Future<String?> requestIdToken();

  /// Quên tài khoản đã chọn, để lần đăng nhập sau được chọn lại.
  Future<void> signOut();
}

class GoogleAuthException implements Exception {
  const GoogleAuthException(this.message);

  /// Câu tiếng Việt hiển thị được cho người dùng.
  final String message;

  @override
  String toString() => 'GoogleAuthException($message)';
}
