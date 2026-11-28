// AI giả của bản xem thử: đoán hành động theo vài từ khóa trong câu.

const _deleteWords = ['xóa', 'xoá', 'hủy', 'huỷ'];
const _updateWords = ['dời', 'đổi', 'sửa', 'chuyển'];
const _askWords = ['?', 'lịch gì', 'có gì', 'bao nhiêu'];

/// Trả `{action, payload}` đúng dạng POST /api/ai/command. [rows] là các lịch
/// chưa xong.
Map<String, Object?> fakeAiCommand(
  String text,
  List<Map<String, Object?>> rows,
  DateTime now,
) {
  final said = text.toLowerCase();
  bool has(List<String> words) => words.any(said.contains);
  if (has(_askWords)) return _answer(_summary(rows));
  final removing = has(_deleteWords);
  if (!removing && !has(_updateWords)) return _create(text, said, now);
  if (rows.isEmpty) return _answer('Không tìm thấy lịch phù hợp.');
  final row = _bestMatch(said, rows);
  final current = {
    for (final key in ['id', 'title', 'remind_at', 'repeat', 'next_at'])
      key: row[key],
  };
  if (removing) {
    return {
      'action': 'delete',
      'payload': {'id': row['id'], 'current': current},
    };
  }
  final moved = DateTime.parse('${row['remind_at']}')
      .add(const Duration(days: 1));
  return {
    'action': 'update',
    'payload': {
      'id': row['id'],
      'remind_at': moved.toUtc().toIso8601String(),
      'current': current,
    },
  };
}

/// Trả `{text, items}` đúng dạng POST /api/ai/summary, gồm các lịch kêu hôm
/// nay (giờ của trình duyệt).
Map<String, Object?> fakeAiSummary(
  List<Map<String, Object?>> rows,
  DateTime now,
) {
  final today = now.toLocal();
  final items = [
    for (final row in rows)
      if (DateTime.parse('${row['remind_at']}').toLocal() case final at
          when at.year == today.year &&
              at.month == today.month &&
              at.day == today.day)
        {'id': row['id'], 'title': row['title'], 'time': row['remind_at']},
  ];
  final titles = items.map((item) => item['title']).join(', ');
  return {
    'text': items.isEmpty
        ? 'Hôm nay bạn không có lịch nào.'
        : 'Hôm nay bạn có ${items.length} việc: $titles.',
    'items': items,
  };
}

/// Giờ hẹn là 15:00 ngày mai; câu có "hôm qua" thì ra giờ đã qua để thử cảnh
/// báo, có "hằng ngày" thì lặp.
Map<String, Object?> _create(String text, String said, DateTime now) {
  final local = now.toLocal();
  final days = said.contains('hôm qua') ? -1 : 1;
  final at = DateTime(local.year, local.month, local.day + days, 15);
  return {
    'action': 'create',
    'payload': {
      'title': text,
      'remind_at': at.toUtc().toIso8601String(),
      'repeat': said.contains('hằng ngày') ? 'daily' : 'none',
    },
  };
}

Map<String, Object?> _answer(String text) => {
  'action': 'answer',
  'payload': {'text': text},
};

String _summary(List<Map<String, Object?>> rows) => rows.isEmpty
    ? 'Bạn chưa có lịch nào.'
    : 'Bạn có ${rows.length} lịch. Gần nhất là ${rows.first['title']}.';

/// Lịch có nhiều từ trong tên xuất hiện trong câu nhất.
Map<String, Object?> _bestMatch(String said, List<Map<String, Object?>> rows) {
  final words = said.split(' ').toSet();
  int score(Map<String, Object?> row) =>
      '${row['title']}'.toLowerCase().split(' ').where(words.contains).length;
  return rows.reduce((best, row) => score(row) > score(best) ? row : best);
}
