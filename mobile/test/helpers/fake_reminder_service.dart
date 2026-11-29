import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/core/reminders/reminder.dart';
import 'package:sayremind/core/reminders/reminder_draft.dart';
import 'package:sayremind/services/reminder_service.dart';

/// 12:00 Thứ Bảy 28/11/2026 giờ Việt Nam.
final testNow = DateTime.utc(2026, 11, 28, 5);

/// Lịch kêu sau [testNow] một khoảng [after] (âm là đã qua).
Reminder reminderAt(
  String id,
  Duration after, {
  String? title,
  Repeat repeat = Repeat.none,
}) => Reminder(
  id: id,
  title: title ?? 'Lịch $id',
  remindAt: testNow.add(after),
  repeat: repeat,
);

class FakeReminderService implements ReminderService {
  FakeReminderService([List<Reminder> items = const []]) : items = [...items];

  List<Reminder> items;

  /// Khác null thì mọi lời gọi ném lỗi này.
  Exception? failure;

  /// Khác null thì mọi lời gọi chờ nó xong mới trả lời.
  Future<void>? gate;

  final List<String> calls = [];

  /// Chạy khi có lời gọi, để chen việc khác vào giữa chừng.
  void Function()? onCall;
  final List<ReminderDraft> created = [];
  final List<Map<String, Object?>> changes = [];

  Future<void> _call(String name) async {
    calls.add(name);
    onCall?.call();
    await gate;
    final error = failure;
    if (error != null) throw error;
  }

  @override
  Future<List<Reminder>> list() async {
    await _call('list');
    return [...items];
  }

  @override
  Future<Reminder> create(ReminderDraft draft) async {
    await _call('create');
    return _keep(draft);
  }

  @override
  Future<List<Reminder>> createMany(List<ReminderDraft> drafts) async {
    await _call('createMany');
    return [for (final draft in drafts) _keep(draft)];
  }

  Reminder _keep(ReminderDraft draft) {
    created.add(draft);
    final saved = Reminder(
      id: 'new-${created.length}',
      title: draft.title,
      note: draft.note,
      remindAt: draft.remindAt,
      repeat: draft.repeat,
    );
    items.add(saved);
    return saved;
  }

  @override
  Future<Reminder> update(String id, Map<String, Object?> change) async {
    await _call('update $id');
    changes.add(change);
    final index = items.indexWhere((r) => r.id == id);
    final saved = Reminder.fromJson({...items[index].toJson(), ...change});
    items[index] = saved;
    return saved;
  }

  @override
  Future<void> delete(String id) async {
    await _call('delete $id');
    items.removeWhere((r) => r.id == id);
  }

  @override
  Future<Reminder> markDone(String id) async {
    await _call('done $id');
    final done = Reminder.fromJson({
      ...items.firstWhere((r) => r.id == id).toJson(),
      'done': true,
    });
    items.removeWhere((r) => r.id == id);
    return done;
  }
}
