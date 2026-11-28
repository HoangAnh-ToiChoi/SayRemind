import 'package:sayremind/core/local_db/reminder_store.dart';
import 'package:sayremind/core/reminders/reminder.dart';

/// Bản lưu trong bộ nhớ cho bản xem thử và test.
class MemoryReminderStore implements ReminderStore {
  MemoryReminderStore([Iterable<Reminder> initial = const []])
    : _items = {for (final item in initial) item.id: item};

  final Map<String, Reminder> _items;

  @override
  Future<List<Reminder>> readAll() async => _items.values.toList();

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {
    _items
      ..clear()
      ..addEntries(reminders.map((r) => MapEntry(r.id, r)));
  }

  @override
  Future<void> upsert(Reminder reminder) async =>
      _items[reminder.id] = reminder;

  @override
  Future<void> delete(String id) async => _items.remove(id);

  @override
  Future<void> clear() async => _items.clear();
}
