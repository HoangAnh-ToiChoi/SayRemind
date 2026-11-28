import '../reminders/reminder.dart';

/// Bản lưu lịch trên máy. Là interface để test và bản xem thử dùng bộ nhớ.
abstract interface class ReminderStore {
  Future<List<Reminder>> readAll();

  /// Thay toàn bộ bản lưu; lịch đã có giữ nguyên mã báo thức.
  Future<void> replaceAll(List<Reminder> reminders);
  Future<void> upsert(Reminder reminder);
  Future<void> delete(String id);

  /// Xóa sạch mọi thứ thuộc phiên đăng nhập, kể cả hàng chờ.
  Future<void> clear();
}
