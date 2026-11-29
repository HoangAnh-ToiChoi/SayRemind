// AI giả của bản xem thử: đoán hành động theo vài từ khóa trong câu.

const _deleteWords = ['xóa', 'xoá', 'hủy', 'huỷ'];
const _updateWords = ['dời', 'đổi', 'sửa', 'chuyển'];
const _askWords = ['?', 'lịch gì', 'có gì', 'bao nhiêu'];
const _weeklyWords = ['thứ tư', 'thứ 4'];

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
  if (has(_weeklyWords)) return _weekly(now);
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

/// Đi học: thứ Tư 07:00 và thứ Bảy 11:00 sắp tới.
Map<String, Object?> _weekly(DateTime now) {
  final local = now.toLocal();
  String next(int weekday, int hour) {
    final ahead = (weekday - local.weekday - 1) % DateTime.daysPerWeek + 1;
    final at = DateTime(local.year, local.month, local.day + ahead, hour);
    return at.toUtc().toIso8601String();
  }

  return {
    'action': 'create_many',
    'payload': {
      'items': [
        for (final (weekday, hour) in [
          (DateTime.wednesday, 7),
          (DateTime.saturday, 11),
        ])
          {
            'title': 'Đi học',
            'remind_at': next(weekday, hour),
            'repeat': 'weekly',
          },
      ],
    },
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
