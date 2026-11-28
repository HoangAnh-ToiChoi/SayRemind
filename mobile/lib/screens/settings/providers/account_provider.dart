import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth_storage/auth_providers.dart';
import '../../../core/google_auth/google_auth_providers.dart';
import '../../../core/local_db/local_db_providers.dart';
import '../../../services/api_exception.dart';
import '../../../services/auth_service.dart';

// Không autoDispose: việc đăng xuất phải chạy trọn dù màn Cài đặt đã đóng
// (ví dụ chuông kêu chen vào giữa chừng)
final accountProvider = Provider<AccountActions>(AccountActions.new);

/// Đăng xuất và xóa tài khoản. Dữ liệu trên máy do gốc app xóa khi thấy trạng
/// thái "đã đăng xuất".
class AccountActions {
  AccountActions(this._ref);

  final Ref _ref;

  /// Số nút Xong bấm lúc mất mạng còn chưa gửi.
  Future<int> unsentDoneCount() async =>
      (await _ref.read(reminderCacheProvider).pendingDone()).length;

  /// Server không trả lời cũng vẫn đăng xuất trên máy này.
  Future<void> logout() async {
    try {
      await _ref.read(authServiceProvider).logout();
    } on ApiException catch (error) {
      debugPrint('Server chưa nhận đăng xuất: ${error.code}');
    }
    await _endSession();
  }

  /// Trả câu lỗi khi server chưa xóa được; khi đó máy giữ nguyên mọi thứ.
  Future<String?> deleteAccount() async {
    try {
      await _ref.read(authServiceProvider).deleteAccount();
    } on ApiException catch (error) {
      return error.message;
    }
    await _endSession();
    return null;
  }

  Future<void> _endSession() async {
    final google = _ref.read(googleAuthClientProvider);
    final storage = _ref.read(authStorageProvider);
    final auth = _ref.read(authStatusProvider.notifier);
    // Kho token hay Google hỏng cũng không được giữ người dùng ở lại phiên
    await _attempt(storage.clear);
    auth.markSignedOut();
    await _attempt(google.signOut);
  }

  Future<void> _attempt(Future<void> Function() task) async {
    try {
      await task();
    } on Exception catch (error) {
      debugPrint('Đăng xuất thiếu một bước: ${error.runtimeType}');
    }
  }
}
