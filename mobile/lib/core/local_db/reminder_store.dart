import '../reminders/reminder.dart';

/// Bản lưu lịch trên máy. Là interface để test và bản xem thử dùng bộ nhớ.
abstract interface class ReminderStore {
  Future<List<Reminder>> readAll();

  /// Thay toàn bộ bản lưu; lịch đã có giữ nguyên mã báo thức.
  Future<void> replaceAll(List<Reminder> reminders);
  Future<void> upsert(Reminder reminder);
  Future<void> delete(String id);

  /// Mã số báo thức của từng lịch, giữ nguyên suốt đời lịch.
  Future<Map<String, int>> alarmIds();

  /// Hàng chờ nút Xong bấm lúc mất mạng.
  Future<List<String>> pendingDone();
  Future<void> addPendingDone(String reminderId);
  Future<void> removePendingDone(String reminderId);

  /// Xóa sạch mọi thứ thuộc phiên đăng nhập, kể cả hàng chờ.
  Future<void> clear();
}
