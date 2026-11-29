import 'package:flutter/material.dart';

import '../helpers/voice_card.dart';
import 'answer_sheet.dart';
import 'confirm_sheet.dart';
import 'delete_card.dart';
import 'multi_confirm_sheet.dart';

/// Chọn thẻ theo loại đề xuất.
class ProposalView extends StatelessWidget {
  const ProposalView({
    super.key,
    required this.heard,
    required this.card,
    required this.onClose,
    required this.onFinished,
    required this.onTalkAgain,
  });

  final String heard;
  final VoiceCard card;
  final VoidCallback onClose;

  /// Đã lưu hoặc xóa xong, kèm câu báo.
  final ValueChanged<String> onFinished;
  final VoidCallback onTalkAgain;

  @override
  Widget build(BuildContext context) {
    void saved() => onFinished('Đã lưu lịch.');
    return switch (card) {
      CreateCard(:final draft) => ConfirmSheet(
        key: ObjectKey(card),
        heard: heard,
        seed: (original: null, initial: draft, entry: null),
        onCancel: onClose,
        onSaved: saved,
      ),
      final CreateManyCard many => MultiConfirmSheet(
        key: ObjectKey(card),
        heard: heard,
        card: many,
        onCancel: onClose,
        onSaved: (count) => onFinished('Đã lưu $count lịch.'),
      ),
      UpdateCard(:final original, :final draft) => ConfirmSheet(
        key: ObjectKey(card),
        heard: heard,
        seed: (original: original, initial: draft, entry: null),
        onCancel: onClose,
        onSaved: saved,
      ),
      DeleteCard(:final reminder) => DeleteCardView(
        key: ObjectKey(card),
        heard: heard,
        reminder: reminder,
        onKeep: onClose,
        onDeleted: () => onFinished('Đã xóa lịch.'),
      ),
      AnswerCard(:final text) => AnswerSheet(
        heard: heard,
        answer: text,
        onClose: onClose,
        onTalkAgain: onTalkAgain,
      ),
    };
  }
}
