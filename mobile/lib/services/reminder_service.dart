import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/reminders/reminder.dart';
import '../core/reminders/reminder_draft.dart';
import 'api_client.dart';
import 'api_exception.dart';

const _path = '/reminders';

final reminderServiceProvider = Provider<ReminderService>(
  (ref) => ApiReminderService(ref.watch(apiClientProvider)),
);

abstract interface class ReminderService {
  /// Các lịch chưa xong.
  Future<List<Reminder>> list();
  Future<Reminder> create(ReminderDraft draft);

  /// Lưu cả bộ bằng một lời gọi: được hết hoặc không được gì.
  Future<List<Reminder>> createMany(List<ReminderDraft> drafts);

  /// [changes] chỉ gồm các trường cần sửa.
  Future<Reminder> update(String id, Map<String, Object?> changes);
  Future<void> delete(String id);
  Future<Reminder> markDone(String id);
}

class ApiReminderService implements ReminderService {
  ApiReminderService(this._client);

  final ApiClient _client;

  @override
  Future<List<Reminder>> list() async => _parseAll(await _client.get(_path));

  @override
  Future<List<Reminder>> createMany(List<ReminderDraft> drafts) async =>
      _parseAll(
        await _client.post(
          '$_path/batch',
          body: {
            'items': [for (final draft in drafts) draft.toJson()],
          },
        ),
      );

  @override
  Future<Reminder> create(ReminderDraft draft) async =>
      _parse(await _client.post(_path, body: draft.toJson()));

  @override
  Future<Reminder> update(String id, Map<String, Object?> changes) async =>
      _parse(await _client.patch(_itemPath(id), body: changes));

  @override
  Future<void> delete(String id) async {
    await _client.delete(_itemPath(id));
  }

  @override
  Future<Reminder> markDone(String id) async =>
      _parse(await _client.patch('${_itemPath(id)}/done'));

  String _itemPath(String id) => '$_path/${Uri.encodeComponent(id)}';

  List<Reminder> _parseAll(Object? data) {
    if (data is! List) throw ApiException.invalidResponse;
    return data.map(_parse).toList();
  }

  Reminder _parse(Object? data) {
    if (data is! Map) throw ApiException.invalidResponse;
    try {
      return Reminder.fromJson(data);
    } on FormatException {
      throw ApiException.invalidResponse;
    }
  }
}
