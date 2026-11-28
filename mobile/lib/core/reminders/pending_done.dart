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
      if (_isTemporary(error)) return;
    }
    // Gửi được, hoặc server từ chối hẳn (lịch đã xóa…): bỏ khỏi hàng chờ
    await cache.write(generation, (store) => store.removePendingDone(id));
  }
}

bool _isTemporary(ApiException error) {
  final status = error.statusCode;
  return status == null || status == 401 || status == 429 || status >= 500;
}
