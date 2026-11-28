import 'package:flutter/foundation.dart';

/// Cờ chờ xóa chỉ có giá trị chừng này. Lâu hơn thì hết phiên là chuyện thường,
/// xóa máy lúc đó sẽ hủy hết báo thức mà người dùng không hay.
const deleteAttemptLifetime = Duration(hours: 24);

/// Cờ còn hiệu lực lúc [now]. Cờ chờ xóa quá hạn hoặc không rõ giờ coi như
/// không có.
Future<PendingCleanup> activePending(AuthStorage storage, DateTime now) async {
  final pending = await storage.readPending();
  if (pending != PendingCleanup.deleteAttempt) return pending;
  final at = await storage.readAttemptAt();
  final recent =
      at != null && now.difference(at).abs() <= deleteAttemptLifetime;
  return recent ? pending : PendingCleanup.none;
}

/// Tài khoản vừa chứng tỏ là còn: bỏ cờ chờ xóa. Không đụng cờ xóa.
Future<void> forgetDeleteAttempt(AuthStorage storage) async {
  try {
    if (await storage.readPending() != PendingCleanup.deleteAttempt) return;
    await storage.savePending(PendingCleanup.none);
  } on Exception catch (error) {
    // Việc đang làm (refresh, tải lịch) vẫn phải thành công
    debugPrint('Không bỏ được cờ chờ xóa: ${error.runtimeType}');
  }
}

class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;
}

/// Việc dọn máy còn dang dở, cất lại để tắt app giữa chừng vẫn làm nốt.
enum PendingCleanup {
  none,

  /// Đã gửi lệnh xóa tài khoản mà chưa biết server xóa chưa: phiên chết lúc
  /// này thì coi như đã xóa.
  deleteAttempt,

  /// Phải xóa dữ liệu trên máy.
  wipe,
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

  Future<PendingCleanup> readPending();

  /// Giờ gửi lệnh xóa tài khoản; null nếu cờ không phải [PendingCleanup.deleteAttempt]
  /// hoặc không rõ giờ.
  Future<DateTime?> readAttemptAt();

  /// [at] chỉ cất cùng [PendingCleanup.deleteAttempt].
  Future<void> savePending(PendingCleanup value, {DateTime? at});
}
