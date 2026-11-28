import '../../services/reminder_service.dart';
import '../local_db/reminder_cache.dart';
import 'pending_done.dart';
import 'reminder.dart';

/// Gửi hàng chờ, tải danh sách rồi thay bản lưu. [changes] đổi mỗi khi người
/// dùng sửa trên máy: danh sách tải dở lúc đó đã cũ nên tải lại.
Future<List<Reminder>> fetchReminders(
  ReminderService service,
  ReminderCache cache,
  int generation,
  int Function() changes, {
  required Future<void> Function() onAccountAlive,
}) async {
  await sendPendingDone(service, cache, generation);
  while (true) {
    final before = changes();
    final listed = await service.list();
    // Danh sách rỗng không chứng minh gì: access token còn hạn của tài khoản
    // đã xóa vẫn có thể được trả về rỗng
    if (listed.isNotEmpty) await onAccountAlive();
    if (before != changes()) continue;
    // Lịch còn trong hàng chờ thì người dùng đã bấm Xong rồi
    final pending = (await cache.pendingDone()).toSet();
    final items = [
      for (final item in listed)
        if (!pending.contains(item.id)) item,
    ];
    await cache.write(generation, (store) => store.replaceAll(items));
    return items;
  }
}
