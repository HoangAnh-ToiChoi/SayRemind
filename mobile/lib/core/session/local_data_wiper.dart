import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../alarm/alarm_providers.dart';
import '../auth_storage/auth_providers.dart';
import '../auth_storage/auth_storage.dart';
import '../local_db/local_db_providers.dart';
import '../notifications/notification_providers.dart';
import '../profile/profile_providers.dart';
import '../settings/settings_providers.dart';

/// Xóa mọi thứ thuộc người dùng trên máy: báo thức (kể cả đang kêu), thông
/// báo (cả tóm tắt sáng đã hẹn), bản lưu, hàng chờ, cài đặt và hồ sơ. Chỉ dùng khi
/// đăng xuất, xóa tài khoản hoặc đổi người dùng.
final localDataWiperProvider = Provider<Future<void> Function()>((ref) {
  final cache = ref.watch(reminderCacheProvider);
  final scheduler = ref.watch(alarmSchedulerProvider);
  final notifier = ref.watch(localNotifierProvider);
  final storage = ref.watch(authStorageProvider);
  final settings = ref.watch(settingsStoreProvider);
  final summary = ref.watch(summaryNotificationSchedulerProvider);
  final profiles = ref.watch(profileStoreProvider);

  // Một phần hỏng không được chặn phần còn lại, cũng không chặn đăng nhập
  Future<void> attempt(Future<void> task) async {
    try {
      await task;
    } on Object catch (error) {
      debugPrint('Không xóa được dữ liệu trên máy: ${error.runtimeType}');
    }
  }

  return () async {
    await Future.wait([
      attempt(cache.clear()),
      attempt(scheduler.cancelAll()),
      attempt(notifier.cancelAll()),
      attempt(summary.cancel()),
      attempt(settings.clear()),
      attempt(profiles.clear()),
    ]);
    // Xóa chủ và cờ sau cùng: tắt app giữa chừng thì lần sau vẫn biết còn dữ
    // liệu và xóa nốt
    await attempt(storage.clearOwner());
    await attempt(storage.savePending(PendingCleanup.none));
  };
});

/// Lúc mở app: làm nốt việc xóa còn dang dở. Trả true khi vừa phải xóa.
final startupWipeProvider = FutureProvider<bool>((ref) async {
  final storage = ref.read(authStorageProvider);
  final wipe = ref.read(localDataWiperProvider);
  try {
    if (await storage.readPending() != PendingCleanup.wipe) return false;
  } on PlatformException catch (error) {
    debugPrint('Không đọc được cờ xóa: ${error.code}');
    return false;
  }
  await wipe();
  return true;
});
