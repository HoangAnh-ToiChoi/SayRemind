import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/api_exception.dart';
import 'reminders_provider.dart';

/// Đánh dấu xong từ nơi không giữ danh sách (màn báo thức). Provider này sống
/// suốt app nên rời màn giữa chừng vẫn gửi xong.
final completeReminderProvider = Provider<Future<void> Function(String id)>(
  (ref) => (id) async {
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
