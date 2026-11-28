import 'package:sayremind/core/local_db/reminder_store.dart';
import 'package:sayremind/core/reminders/reminder.dart';

/// Bản lưu trong bộ nhớ cho bản xem thử và test.
class MemoryReminderStore implements ReminderStore {
  MemoryReminderStore([Iterable<Reminder> initial = const []])
    : _items = {for (final item in initial) item.id: item};

  final Map<String, Reminder> _items;

  final Map<String, int> _alarmIds = {};
  final Set<String> _pending = {};
  var _lastAlarmId = 0;

  @override
  Future<Map<String, int>> alarmIds() async => {
    for (final id in _items.keys)
      id: _alarmIds.putIfAbsent(id, () => ++_lastAlarmId),
  };

  @override
  Future<List<String>> pendingDone() async => _pending.toList();

  @override
  Future<void> addPendingDone(String reminderId) async =>
      _pending.add(reminderId);

  @override
  Future<void> removePendingDone(String reminderId) async =>
      _pending.remove(reminderId);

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
  Future<void> clear() async {
    _items.clear();
    _pending.clear();
  }
}
