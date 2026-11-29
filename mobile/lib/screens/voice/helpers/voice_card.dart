import '../../../core/recurrence/next_occurrence.dart';
import '../../../core/reminders/reminder.dart';
import '../../../core/reminders/reminder_draft.dart';
import '../../../services/ai_service.dart';

const notFoundAnswer = 'Không tìm thấy lịch phù hợp.';
const unchangedAnswer = 'Lịch này đã đúng như bạn nói, không có gì để sửa.';

/// Thẻ hiện cho người dùng. Chưa bấm xác nhận thì chưa có gì thay đổi.
sealed class VoiceCard {
  const VoiceCard();
}

final class CreateCard extends VoiceCard {
  const CreateCard(this.draft);

  final ReminderDraft draft;
}

/// Một việc nhắc nhiều thứ trong tuần, mỗi phần tử là một lịch hằng tuần.
final class CreateManyCard extends VoiceCard {
  const CreateManyCard(this.drafts);

  final List<ReminderDraft> drafts;
}

final class UpdateCard extends VoiceCard {
  const UpdateCard(this.original, this.draft);

  final Reminder original;

  /// Lịch sau khi sửa.
  final ReminderDraft draft;
}

final class DeleteCard extends VoiceCard {
  const DeleteCard(this.reminder);

  final Reminder reminder;
}

final class AnswerCard extends VoiceCard {
  const AnswerCard(this.text);

  final String text;
}

/// Id của lịch mà đề xuất muốn đụng tới; null nếu không đụng lịch nào.
String? targetId(AiProposal proposal) {
  if (proposal.action != 'update' && proposal.action != 'delete') return null;
  final id = proposal.payload['id'];
  return id is String ? id : null;
}

/// [find] tra lịch trên máy: id không có ở đó thì không được làm gì. Bản "cũ"
/// luôn lấy từ máy vì `payload.current` không có ghi chú.
/// Ném [FormatException] khi payload sai dạng.
VoiceCard toVoiceCard(
  AiProposal proposal, {
  required Reminder? Function(String id) find,
}) {
  final payload = proposal.payload;
  switch (proposal.action) {
    case 'create':
      return CreateCard(_newDraft(payload));
    case 'create_many':
      return CreateManyCard(_manyDrafts(payload));
    case 'answer':
      return AnswerCard(_required(payload, 'text'));
    case 'update' || 'delete':
      final reminder = find(_required(payload, 'id'));
      if (reminder == null) return const AnswerCard(notFoundAnswer);
      if (proposal.action == 'delete') return DeleteCard(reminder);
      final draft = _changedDraft(reminder, payload);
      return draft.changesFrom(reminder).isEmpty
          ? const AnswerCard(unchangedAnswer)
          : UpdateCard(reminder, draft);
    default:
      throw FormatException('action lạ: ${proposal.action}');
  }
}

ReminderDraft _newDraft(Map<Object?, Object?> payload) => ReminderDraft(
  title: _required(payload, 'title'),
  remindAt: _time(_required(payload, 'remind_at')),
  repeat: _repeat(_required(payload, 'repeat')),
  note: _note(payload['note']),
);

// Thẻ này chỉ cho lịch hằng tuần cùng một tên: khác dạng đó thì không nhận
List<ReminderDraft> _manyDrafts(Map<Object?, Object?> payload) {
  final items = payload['items'];
  if (items is! List || items.length < 2) {
    throw const FormatException('items phải có từ 2 lịch');
  }
  final drafts = [
    for (final item in items)
      if (item is Map<Object?, Object?>)
        _newDraft(item)
      else
        throw const FormatException('item sai dạng'),
  ];
  final sameShape = drafts.every(
    (draft) =>
        draft.repeat == Repeat.weekly && draft.title == drafts.first.title,
  );
  if (!sameShape) throw const FormatException('items không cùng một việc');
  return drafts;
}

/// Trường nào AI không gửi thì giữ như cũ; `note: null` là xóa ghi chú.
ReminderDraft _changedDraft(Reminder old, Map<Object?, Object?> payload) {
  bool has(String key) => payload.containsKey(key);
  return ReminderDraft(
    title: has('title') ? _required(payload, 'title') : old.title,
    remindAt: has('remind_at')
        ? _time(_required(payload, 'remind_at'))
        : old.remindAt,
    repeat: has('repeat') ? _repeat(_required(payload, 'repeat')) : old.repeat,
    note: has('note') ? _note(payload['note']) : old.note,
  );
}

String _required(Map<Object?, Object?> payload, String key) {
  final value = payload[key];
  if (value is String && value.trim().isNotEmpty) return value.trim();
  throw FormatException('thiếu $key');
}

DateTime _time(String value) => DateTime.parse(value).toUtc();

Repeat _repeat(String value) =>
    Repeat.values.asNameMap()[value] ??
    (throw FormatException('repeat lạ: $value'));

String? _note(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;
