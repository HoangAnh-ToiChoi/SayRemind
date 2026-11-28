import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../reminders/reminder.dart';
import 'reminder_store.dart';

const _fileName = 'sayremind.db';
const _reminders = 'reminders';
const _pendingDone = 'pending_done';
const _columns = [
  'id',
  'user_id',
  'title',
  'note',
  'remind_at',
  'repeat',
  'done',
  'created_at',
  'updated_at',
];

// alarm_id là số nguyên ổn định để đặt báo thức; AUTOINCREMENT không cấp lại số
const _schema = [
  '''
  CREATE TABLE $_reminders (
    alarm_id INTEGER PRIMARY KEY AUTOINCREMENT,
    id TEXT NOT NULL UNIQUE,
    user_id TEXT,
    title TEXT NOT NULL,
    note TEXT,
    remind_at TEXT NOT NULL,
    repeat TEXT NOT NULL,
    done INTEGER NOT NULL,
    created_at TEXT,
    updated_at TEXT
  )''',
  '''
  CREATE TABLE $_pendingDone (
    reminder_id TEXT PRIMARY KEY,
    created_at TEXT NOT NULL
  )''',
];

class SqfliteReminderStore implements ReminderStore {
  Future<Database>? _database;

  Future<Database> _open() async {
    try {
      return await (_database ??= _create());
    } on Exception {
      // Cho lần sau mở lại
      _database = null;
      rethrow;
    }
  }

  Future<Database> _create() async => openDatabase(
    p.join(await getDatabasesPath(), _fileName),
    version: 1,
    onCreate: (db, version) async {
      for (final statement in _schema) {
        await db.execute(statement);
      }
    },
  );

  @override
  Future<List<Reminder>> readAll() async {
    final db = await _open();
    final rows = await db.query(_reminders, columns: _columns);
    return rows.map(Reminder.fromJson).toList();
  }

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {
    final db = await _open();
    await db.transaction((txn) async {
      final keep = reminders.map((r) => r.id).toSet();
      final saved = await txn.query(_reminders, columns: ['id']);
      for (final row in saved) {
        if (!keep.contains(row['id'])) await _remove(txn, row['id']);
      }
      for (final reminder in reminders) {
        await _put(txn, reminder);
      }
    });
  }

  @override
  Future<void> upsert(Reminder reminder) async => _put(await _open(), reminder);

  @override
  Future<void> delete(String id) async => _remove(await _open(), id);

  @override
  Future<Map<String, int>> alarmIds() async {
    final db = await _open();
    final rows = await db.query(_reminders, columns: ['id', 'alarm_id']);
    return {
      for (final row in rows)
        if (row case {'id': final String id, 'alarm_id': final int alarmId})
          id: alarmId,
    };
  }

  @override
  Future<List<String>> pendingDone() async {
    final db = await _open();
    final rows = await db.query(_pendingDone, orderBy: 'created_at');
    return [
      for (final row in rows)
        if (row['reminder_id'] case final String id) id,
    ];
  }

  @override
  Future<void> addPendingDone(String reminderId) async {
    final db = await _open();
    await db.insert(_pendingDone, {
      'reminder_id': reminderId,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  @override
  Future<void> removePendingDone(String reminderId) async {
    final db = await _open();
    await db.delete(
      _pendingDone,
      where: 'reminder_id = ?',
      whereArgs: [reminderId],
    );
  }

  @override
  Future<void> clear() async {
    final db = await _open();
    await db.transaction((txn) async {
      await txn.delete(_reminders);
      await txn.delete(_pendingDone);
    });
  }

  // Cập nhật trước, chưa có mới chèn: REPLACE sẽ đổi mất alarm_id
  Future<void> _put(DatabaseExecutor db, Reminder reminder) async {
    final row = {...reminder.toJson(), 'done': reminder.done ? 1 : 0};
    final updated = await db.update(
      _reminders,
      row,
      where: 'id = ?',
      whereArgs: [reminder.id],
    );
    if (updated == 0) await db.insert(_reminders, row);
  }

  Future<void> _remove(DatabaseExecutor db, Object? id) =>
      db.delete(_reminders, where: 'id = ?', whereArgs: [id]);
}
