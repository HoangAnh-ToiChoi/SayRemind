import 'sample_data.dart';

/// Kết quả một lời gọi: [error] khác null là lỗi theo mã của backend.
typedef FakeResult = ({
  int status,
  Object? data,
  String? error,
  String message,
});

const _basePath = '/api/reminders';

/// Nút Xong giả không bao giờ gửi được, cho `?unsent=1`.
const unsentDoneId = 'preview-unsent';

FakeResult _ok(Object? data) =>
    (status: 200, data: data, error: null, message: 'OK');

FakeResult _fail(int status, String error, String message) =>
    (status: status, data: null, error: error, message: message);

/// Bảng lịch trong bộ nhớ, cư xử như API thật ở những chỗ giao diện thấy được.
class FakeRemindersBackend {
  FakeRemindersBackend({bool empty = false, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    if (!empty) _rows.addAll(sampleReminders(_clock()));
  }

  final DateTime Function() _clock;
  final List<Map<String, Object?>> _rows = [];
  var _created = 0;

  /// Các lịch chưa xong.
  List<Map<String, Object?>> get openRows =>
      _rows.where((r) => r['done'] != true).toList();

  /// Trả null nếu đường dẫn không thuộc nhóm lịch.
  FakeResult? handle(String method, String path, Object? body) {
    if (!path.startsWith(_basePath)) return null;
    final parts = path.substring(_basePath.length).split('/')..removeAt(0);
    return switch ((method, parts)) {
      ('GET', []) => _ok(openRows),
      ('POST', []) => _create(_fields(body)),
      ('POST', ['batch']) => _createMany(_fields(body)),
      ('PATCH', [final id]) => _update(id, _fields(body)),
      ('PATCH', [final id, 'done']) => _markDone(id),
      ('DELETE', [final id]) => _delete(id),
      _ => null,
    };
  }

  Map<String, Object?> _fields(Object? body) =>
      body is Map ? body.cast<String, Object?>() : {};

  FakeResult _create(Map<String, Object?> fields) {
    if (_isPast(fields)) return _pastError();
    final now = _clock().toUtc().toIso8601String();
    final row = <String, Object?>{
      'note': null,
      'repeat': 'none',
      ...fields,
      'id': 'preview-new-${++_created}',
      'user_id': sampleUser['id'],
      'done': false,
      'created_at': now,
      'updated_at': now,
    };
    _rows.add(row);
    return _ok(row);
  }

  FakeResult _createMany(Map<String, Object?> body) {
    final items = body['items'];
    if (items is! List) return _fail(400, 'VALIDATION_ERROR', 'Thiếu items');
    return _ok([for (final item in items) _create(_fields(item)).data]);
  }

  FakeResult _update(String id, Map<String, Object?> changes) {
    final index = _indexOf(id);
    if (index < 0) return _notFound();
    final merged = {..._rows[index], ...changes};
    final timeChanged =
        changes.containsKey('remind_at') || changes.containsKey('repeat');
    if (timeChanged && _isPast(merged)) return _pastError();
    if (timeChanged) merged['done'] = false;
    _rows[index] = merged;
    return _ok(merged);
  }

  FakeResult _markDone(String id) {
    // Lỗi tạm thời: app giữ nút Xong trong hàng chờ
    if (id == unsentDoneId) {
      return _fail(503, 'SERVER_BUSY', 'Máy chủ đang bận.');
    }
    final index = _indexOf(id);
    if (index < 0) return _notFound();
    if (_rows[index]['repeat'] != 'none') {
      return _fail(
        400,
        'REMINDER_REPEATING_CANNOT_DONE',
        'Lịch lặp không thể đánh dấu xong.',
      );
    }
    _rows[index] = {..._rows[index], 'done': true};
    return _ok(_rows[index]);
  }

  FakeResult _delete(String id) {
    final index = _indexOf(id);
    if (index < 0) return _notFound();
    _rows.removeAt(index);
    return _ok({'id': id});
  }

  int _indexOf(String id) => _rows.indexWhere((r) => r['id'] == id);

  bool _isPast(Map<String, Object?> row) {
    final at = DateTime.tryParse('${row['remind_at']}');
    return (row['repeat'] ?? 'none') == 'none' &&
        at != null &&
        !at.isAfter(_clock());
  }

  FakeResult _pastError() => _fail(
    400,
    'REMINDER_IN_PAST',
    'Lịch không lặp phải có giờ nhắc ở tương lai.',
  );

  FakeResult _notFound() =>
      _fail(404, 'REMINDER_NOT_FOUND', 'Không tìm thấy lịch nhắc.');
}
