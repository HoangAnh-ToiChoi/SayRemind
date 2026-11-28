import '../../services/api_exception.dart';
import '../../services/reminder_service.dart';
import '../local_db/reminder_cache.dart';

/// Gửi lại các nút Xong bấm lúc mất mạng.
Future<void> sendPendingDone(
  ReminderService service,
  ReminderCache cache,
  int generation,
) async {
  for (final id in await cache.pendingDone()) {
    // Đã đăng xuất giữa chừng thì không gửi tiếp bằng phiên khác
    if (cache.generation != generation) return;
    try {
      await service.markDone(id);
    } on ApiException catch (error) {
      if (error.isTemporary) return;
    }
    // Gửi được, hoặc server từ chối hẳn (lịch đã xóa…): bỏ khỏi hàng chờ
    await cache.write(generation, (store) => store.removePendingDone(id));
  }
}

/// Xếp nút Xong vào hàng chờ và bỏ lịch khỏi bản lưu.
Future<void> queueDone(ReminderCache cache, int generation, String id) =>
    cache.write(generation, (store) async {
      await store.addPendingDone(id);
      await store.delete(id);
    });
