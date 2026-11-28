import '../../services/api_exception.dart';
import 'reminder.dart';

class RemindersState {
  const RemindersState({
    this.items = const [],
    this.syncing = false,
    this.syncError,
  });

  final List<Reminder> items;

  /// Đang hỏi server trong khi vẫn hiện [items].
  final bool syncing;

  /// Lần đồng bộ gần nhất thất bại, [items] là bản cũ.
  final ApiException? syncError;

  Reminder? find(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }
}
