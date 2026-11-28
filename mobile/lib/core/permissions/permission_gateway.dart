import 'app_permission.dart';

/// Hỏi và xin quyền của máy. Là interface để test và bản xem thử dùng bản giả.
abstract interface class PermissionGateway {
  Future<bool> isGranted(AppPermission permission);

  /// Hiện hộp xin quyền hoặc mở trang cài đặt. Người dùng có thể trả lời sau
  /// khi hàm đã xong, nên nơi gọi hỏi lại [isGranted] khi app trở lại.
  Future<void> request(AppPermission permission);
}
