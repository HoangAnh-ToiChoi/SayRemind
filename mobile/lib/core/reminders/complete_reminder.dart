import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/api_exception.dart';
import '../auth_storage/auth_providers.dart';
import '../local_db/local_db_providers.dart';
import '../notifications/notification_providers.dart';
import 'pending_done.dart';
import 'reminders_provider.dart';

/// Đánh dấu xong từ nơi không giữ danh sách (màn báo thức). Provider này sống
/// suốt app nên rời màn giữa chừng vẫn gửi xong.
final completeReminderProvider = Provider<Future<void> Function(String id)>(
  (ref) => (id) async {
    // Không còn phiên thì không gọi server: chờ đăng nhập lại rồi gửi
    if (ref.read(authStatusProvider) != AuthStatus.signedIn) {
      final cache = ref.read(reminderCacheProvider);
      await queueDone(cache, cache.generation, id);
      await ref.read(summaryNotificationSchedulerProvider).reschedule();
      return;
    }
    // Giữ danh sách sống tới khi xong, kể cả khi chưa màn nào dùng nó
    final alive = ref.listen(remindersProvider, (_, _) {});
    try {
      await ref.read(remindersProvider.notifier).markDone(id);
    } on ApiException catch (error) {
      // Chuông đã tắt; lịch còn trong danh sách để bấm Xong lại
      debugPrint('Không đánh dấu xong được: ${error.code}');
    } finally {
      alive.close();
    }
  },
);
