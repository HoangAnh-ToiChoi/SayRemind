import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_providers.dart';
import '../../../core/recurrence/next_occurrence.dart';
import '../../../core/reminders/form/validate_reminder.dart';
import '../../../core/reminders/reminder_draft.dart';
import '../../../core/reminders/reminders_provider.dart';
import '../../../core/timezone/device_timezone.dart';
import '../../../services/api_exception.dart';
import '../helpers/multi_slots.dart';
import '../helpers/voice_card.dart';
import 'multi_create_state.dart';

/// Nội dung đang sửa trên thẻ nhiều lịch. Chỉ [MultiCreateNotifier.save] mới
/// gửi lên server.
final multiCreateProvider = NotifierProvider.autoDispose
    .family<MultiCreateNotifier, MultiCreateState, CreateManyCard>(
      MultiCreateNotifier.new,
    );

class MultiCreateNotifier extends Notifier<MultiCreateState> {
  MultiCreateNotifier(this.card);

  final CreateManyCard card;

  @override
  MultiCreateState build() {
    // Giữ danh sách sống để lưu xong còn ghi bản lưu và đặt báo thức
    ref.listen(remindersProvider, (_, _) {});
    final first = card.drafts.first;
    return MultiCreateState(
      title: first.title,
      note: first.note ?? '',
      slots: [
        for (final draft in card.drafts) (at: draft.remindAt, selected: true),
      ],
    );
  }

  void setTitle(String title) => state = state.copyWith(title: title);

  void setNote(String note) => state = state.copyWith(note: note);

  void toggle(int index) =>
      _replace(index, (slot) => (at: slot.at, selected: !slot.selected));

  void setTime(int index, int hour, int minute) => _replace(
    index,
    (slot) => (
      at: retime(
        slot.at,
        hour,
        minute,
        clock: ref.read(wallClockProvider),
        now: ref.read(clockProvider)(),
      ),
      // Vừa chỉnh giờ nghĩa là muốn giữ dòng đó
      selected: true,
    ),
  );

  void _replace(int index, Slot Function(Slot slot) change) {
    state = state.copyWith(
      slots: [
        for (final (i, slot) in state.slots.indexed)
          i == index ? change(slot) : slot,
      ],
    );
  }

  /// true khi đã lưu xong.
  Future<bool> save() async {
    final current = state;
    if (current.busy || current.selectedCount == 0) return false;
    final title = current.title.trim();
    if (title.isEmpty) {
      state = current.copyWith(titleError: emptyTitleError);
      return false;
    }
    state = current.copyWith(busy: true);
    try {
      await ref
          .read(remindersProvider.notifier)
          .createMany(_drafts(current, title));
      return ref.mounted;
    } on ApiException catch (error) {
      if (ref.mounted) {
        state = state.copyWith(busy: false, submitError: error.message);
      }
      return false;
    }
  }

  List<ReminderDraft> _drafts(MultiCreateState from, String title) {
    final note = from.note.trim();
    return [
      for (final slot in from.slots)
        if (slot.selected)
          ReminderDraft(
            title: title,
            remindAt: slot.at,
            repeat: Repeat.weekly,
            note: note.isEmpty ? null : note,
          ),
    ];
  }
}
