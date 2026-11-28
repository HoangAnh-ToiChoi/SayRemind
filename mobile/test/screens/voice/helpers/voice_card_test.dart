import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/core/reminders/reminder.dart';
import 'package:sayremind/screens/voice/helpers/voice_card.dart';
import 'package:sayremind/services/ai_service.dart';

void main() {
  final saved = Reminder(
    id: 'a',
    title: 'Đi nha sĩ',
    note: 'Mang sổ khám',
    remindAt: DateTime.utc(2026, 12, 1, 8),
  );
  VoiceCard card(String action, Map<String, Object?> payload) => toVoiceCard(
    AiProposal(action: action, payload: payload),
    find: (id) => id == saved.id ? saved : null,
  );

  test('create: giờ có offset đổi về UTC', () {
    final result = card('create', {
      'title': 'Họp',
      'remind_at': '2026-11-29T15:00:00+07:00',
      'repeat': 'weekly',
      'note': null,
    });

    final draft = (result as CreateCard).draft;
    expect(draft.title, 'Họp');
    expect(draft.remindAt, DateTime.utc(2026, 11, 29, 8));
    expect(draft.repeat, Repeat.weekly);
    expect(draft.note, isNull);
  });

  test('update: trường không gửi giữ theo bản trên máy, kể cả ghi chú', () {
    final result = card('update', {
      'id': 'a',
      'remind_at': '2026-12-01T16:00:00+07:00',
      // current không có note: không được lấy nó làm bản cũ
      'current': {'id': 'a', 'title': 'tên khác'},
    });

    result as UpdateCard;
    expect(result.original, same(saved));
    expect(result.draft.title, 'Đi nha sĩ');
    expect(result.draft.note, 'Mang sổ khám');
    expect(result.draft.remindAt, DateTime.utc(2026, 12, 1, 9));
    expect(result.draft.changesFrom(saved).keys, ['remind_at']);
  });

  test('update: note null là xóa ghi chú', () {
    final result = card('update', {'id': 'a', 'note': null});

    expect((result as UpdateCard).draft.note, isNull);
  });

  test('update không đổi gì thì chỉ trả lời', () {
    final result = card('update', {'id': 'a', 'title': 'Đi nha sĩ'});

    expect((result as AnswerCard).text, unchangedAnswer);
  });

  test('delete dùng lịch trên máy', () {
    final result = card('delete', {'id': 'a'});

    expect((result as DeleteCard).reminder, same(saved));
  });

  for (final action in ['update', 'delete']) {
    test('$action với id app không biết thì không được làm gì', () {
      final result = card(action, {'id': 'la', 'title': 'x'});

      expect((result as AnswerCard).text, notFoundAnswer);
    });
  }

  test('answer giữ nguyên câu', () {
    final result = card('answer', {'text': 'Có 2 lịch.'});

    expect((result as AnswerCard).text, 'Có 2 lịch.');
  });

  final broken = <String, (String, Map<String, Object?>)>{
    'action lạ': ('drop', {}),
    'create thiếu giờ': ('create', {'title': 'a', 'repeat': 'none'}),
    'create tiêu đề trống': (
      'create',
      {'title': ' ', 'remind_at': '2026-11-29T15:00:00Z', 'repeat': 'none'},
    ),
    'repeat lạ': ('update', {'id': 'a', 'repeat': 'yearly'}),
    'giờ hỏng': ('update', {'id': 'a', 'remind_at': 'mai'}),
    'delete thiếu id': ('delete', {}),
    'answer thiếu chữ': ('answer', {}),
  };
  for (final entry in broken.entries) {
    test('${entry.key}: FormatException', () {
      final (action, payload) = entry.value;

      expect(() => card(action, payload), throwsFormatException);
    });
  }

  test('targetId chỉ có ở update và delete', () {
    String? target(String action) =>
        targetId(AiProposal(action: action, payload: const {'id': 'a'}));

    expect(target('update'), 'a');
    expect(target('delete'), 'a');
    expect(target('create'), isNull);
    expect(target('answer'), isNull);
  });
}
