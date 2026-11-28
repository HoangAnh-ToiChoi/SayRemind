import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_providers.dart';
import '../../../core/format/date_labels.dart';
import '../../../core/recurrence/next_occurrence.dart';
import '../../../core/reminders/form/form_seed.dart';
import '../../../core/reminders/form/reminder_form_provider.dart';
import '../../../core/reminders/reminder.dart';
import '../../../core/timezone/device_timezone.dart';
import '../../../core/widgets/delete_confirm_dialog.dart';
import '../../../core/widgets/slide_in.dart';

/// Hỏi lại trước khi xóa lịch AI đề xuất; lỗi hiện ngay trên hộp.
class DeleteCardView extends ConsumerStatefulWidget {
  const DeleteCardView({
    super.key,
    required this.heard,
    required this.reminder,
    required this.onKeep,
    required this.onDeleted,
  });

  final String heard;
  final Reminder reminder;
  final VoidCallback onKeep;
  final VoidCallback onDeleted;

  @override
  ConsumerState<DeleteCardView> createState() => _DeleteCardViewState();
}

class _DeleteCardViewState extends ConsumerState<DeleteCardView> {
  late final FormSeed _seed = (
    original: widget.reminder,
    initial: null,
    entry: null,
  );

  Future<void> _delete() async {
    final notifier = ref.read(reminderFormProvider(_seed).notifier);
    if (await notifier.delete() && mounted) widget.onDeleted();
  }

  // Lịch lặp thì ghi lần kêu kế tiếp, không phải lần đầu tiên
  String _when() {
    final reminder = widget.reminder;
    final next = nextOccurrence(
      remindAt: reminder.remindAt,
      repeat: reminder.repeat,
      after: ref.read(clockProvider)(),
      timezone: ref.read(timezoneProvider),
    );
    final clock = ref.read(wallClockProvider);
    return fullDateTimeLabel(clock.wallTimeOf(next ?? reminder.remindAt));
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(reminderFormProvider(_seed));
    final busy = form.busy != null;
    return PopScope(
      canPop: !busy,
      child: SlideIn(
        child: DeleteReminderDialog(
          heard: widget.heard,
          title: widget.reminder.title,
          when: _when(),
          repeat: widget.reminder.repeat,
          busy: busy,
          error: form.submitError,
          onKeep: widget.onKeep,
          onDelete: _delete,
        ),
      ),
    );
  }
}
