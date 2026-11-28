import 'package:flutter/foundation.dart';

import '../reminders/reminder.dart';
import 'reminder_store.dart';

/// Lớp chắn quanh bản lưu: không để lịch của tài khoản này lộ sang tài khoản
/// khác, và bản lưu hỏng không làm hỏng màn hình.
class ReminderCache {
  ReminderCache(this._store);

  final ReminderStore _store;

  int _generation = 0;
  // Xóa chưa thành công thì không được đọc dữ liệu cũ
  bool _mustClear = false;
  Future<void> _queue = Future.value();

  /// Đổi mỗi lần xóa. Lấy trước khi gọi mạng rồi đưa lại cho [write]: phản
  /// hồi về sau khi đã đăng xuất sẽ bị bỏ.
  int get generation => _generation;

  Future<List<Reminder>> readAll() =>
      _read(const [], (store) => store.readAll());

  Future<Map<String, int>> alarmIds() =>
      _read(const {}, (store) => store.alarmIds());

  Future<List<String>> pendingDone() =>
      _read(const [], (store) => store.pendingDone());

  Future<T> _read<T>(
    T fallback,
    Future<T> Function(ReminderStore store) load,
  ) => _enqueue(() async {
    if (!await _ensureCleared()) return fallback;
    try {
      return await load(_store);
    } on Exception catch (error) {
      debugPrint('Không đọc được bản lưu: ${error.runtimeType}');
      return fallback;
    }
  });

  Future<void> write(
    int generation,
    Future<void> Function(ReminderStore store) change,
  ) => _enqueue(() async {
    if (generation != _generation || !await _ensureCleared()) return;
    try {
      await change(_store);
    } on Exception catch (error) {
      debugPrint('Không ghi được bản lưu: ${error.runtimeType}');
    }
  });

  Future<void> clear() {
    _generation++;
    _mustClear = true;
    return _enqueue(_ensureCleared);
  }

  Future<bool> _ensureCleared() async {
    if (!_mustClear) return true;
    try {
      await _store.clear();
      _mustClear = false;
    } on Exception catch (error) {
      debugPrint('Không xóa được bản lưu: ${error.runtimeType}');
    }
    return !_mustClear;
  }

  // Chạy lần lượt để lệnh xóa không chen giữa một lệnh ghi đang dở
  Future<T> _enqueue<T>(Future<T> Function() task) {
    final result = _queue.then((_) => task());
    _queue = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}
