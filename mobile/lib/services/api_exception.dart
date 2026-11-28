/// Lỗi gọi API mà phần còn lại của app nhìn thấy (không lộ kiểu của dio).
class ApiException implements Exception {
  const ApiException({
    required this.message,
    required this.code,
    this.statusCode,
  });

  static const networkCode = 'NETWORK_ERROR';
  static const invalidResponseCode = 'INVALID_RESPONSE';
  static const unknownCode = 'UNKNOWN_ERROR';

  static const network = ApiException(
    message: 'Chưa kết nối được máy chủ. Bạn xem lại mạng nhé.',
    code: networkCode,
  );

  static const invalidResponse = ApiException(
    message: 'Máy chủ trả về dữ liệu không đọc được.',
    code: invalidResponseCode,
  );

  /// Câu tiếng Việt hiển thị được cho người dùng.
  final String message;

  /// Mã chữ UPPER_SNAKE_CASE (trường `error` của backend).
  final String code;
  final int? statusCode;

  bool get isNetwork => code == networkCode;

  /// Gửi lại sau có thể được: mất mạng, hết phiên, quá tải, lỗi máy chủ.
  bool get isTemporary {
    final status = statusCode;
    return status == null || status == 401 || status == 429 || status >= 500;
  }

  @override
  String toString() => 'ApiException($code, $statusCode)';
}
