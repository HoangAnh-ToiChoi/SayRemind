import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth_storage/auth_providers.dart';
import '../../../core/auth_storage/auth_storage.dart';
import '../../../core/clock/clock_providers.dart';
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
    // Ghi ngay: tắt app lúc đang chờ server thì lần mở sau vẫn xóa
    await _savePending(PendingCleanup.wipe);
    try {
      await _ref.read(authServiceProvider).logout();
    } on ApiException catch (error) {
      debugPrint('Server chưa nhận đăng xuất: ${error.code}');
    }
    await _endSession();
  }

  /// Trả câu lỗi khi server chưa xóa được; khi đó máy giữ nguyên mọi thứ.
  Future<String?> deleteAccount() async {
    // Server có thể xóa xong mà câu trả lời bị mất
    final attemptAt = _ref.read(clockProvider)();
    await _savePending(PendingCleanup.deleteAttempt, at: attemptAt);
    try {
      await _ref.read(authServiceProvider).deleteAccount();
    } on ApiException catch (error) {
      // 401: phiên đã được xử lý ở deadSessionProvider
      final status = error.statusCode;
      if (status != 401) {
        // Server trả lời lỗi khác là chắc chưa xóa. Không có trả lời thì chưa
        // biết: ghi lại cờ, vì refresh giữa chừng có thể đã bỏ nó
        await _savePending(
          status == null ? PendingCleanup.deleteAttempt : PendingCleanup.none,
          at: attemptAt,
        );
      }
      return error.message;
    }
    await _savePending(PendingCleanup.wipe);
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

  Future<void> _savePending(PendingCleanup value, {DateTime? at}) =>
      _attempt(() => _ref.read(authStorageProvider).savePending(value, at: at));

  Future<void> _attempt(Future<void> Function() task) async {
    try {
      await task();
    } on Exception catch (error) {
      debugPrint('Đăng xuất thiếu một bước: ${error.runtimeType}');
    }
  }
}
