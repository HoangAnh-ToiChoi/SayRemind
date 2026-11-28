import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_providers.dart';
import '../../../core/format/date_labels.dart';
import '../../../core/reminders/form/form_seed.dart';
import '../../../core/reminders/form/reminder_form_provider.dart';
import '../../../core/reminders/form/reminder_form_state.dart';
import '../../../core/reminders/form/validate_reminder.dart';
import '../../../core/reminders/reminder.dart';
import '../../../core/timezone/device_timezone.dart';
import '../../../core/widgets/date_time_fields.dart';
import '../../../core/widgets/delete_confirm_dialog.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/repeat_picker.dart';
import '../../../core/widgets/revealed_banner.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import 'submit_bar.dart';
import '../../../theme/app_icons.dart';

class ReminderFormView extends ConsumerWidget {
  const ReminderFormView({
    super.key,
    required this.seed,
    required this.onFinished,
  });

  final FormSeed seed;

  /// Lưu hoặc xóa xong.
  final VoidCallback onFinished;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = reminderFormProvider(seed);
    final form = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final today = ref
        .watch(wallClockProvider)
        .wallTimeOf(ref.watch(clockProvider)());
    final busy = form.busy != null;

    Future<void> run(Future<bool> Function() action) async {
      FocusManager.instance.primaryFocus?.unfocus();
      if (await action() && context.mounted) onFinished();
    }

    Future<void> confirmAndDelete(Reminder reminder) async {
      final confirmed = await confirmDeleteReminder(
        context,
        title: reminder.title,
        when: fullDateTimeLabel(
          ref.read(wallClockProvider).wallTimeOf(reminder.remindAt),
        ),
        repeat: reminder.repeat,
      );
      if (confirmed && context.mounted) await run(notifier.delete);
    }

    final existing = seed.original;
    final notice = seed.entry?.notice;
    final short =
        MediaQuery.sizeOf(context).height < AppSizes.shortScreenHeight;
    final submitError = form.submitError;
    void retry() =>
        run(form.failed == FormAction.delete ? notifier.delete : notifier.save);
    return PopScope(
      canPop: !busy,
      child: Column(
        children: [
          Expanded(
            child: AbsorbPointer(
              absorbing: busy,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSizes.s16,
                  children: [
                    if (notice != null)
                      StatusBanner(
                        title: notice.title,
                        message: notice.message,
                        kind: StatusKind.warning,
                        icon: AppIcons.micOff,
                      ),
                    if (short && submitError != null)
                      RevealedBanner(message: submitError, onRetry: retry),
                    LabeledField(
                      label: 'Nội dung',
                      child: TextFormField(
                        key: const Key('titleField'),
                        initialValue: form.title,
                        readOnly: busy,
                        maxLength: titleMaxLength,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        onChanged: notifier.setTitle,
                        decoration: InputDecoration(
                          hintText: 'Bạn muốn được nhắc việc gì?',
                          errorText: form.titleError,
                          counterText: '',
                        ),
                      ),
                    ),
                    LabeledField(
                      label: 'Ghi chú',
                      hint: '(không bắt buộc)',
                      child: TextFormField(
                        key: const Key('noteField'),
                        initialValue: form.note,
                        readOnly: busy,
                        maxLength: noteMaxLength,
                        minLines: 3,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: notifier.setNote,
                        decoration: const InputDecoration(counterText: ''),
                      ),
                    ),
                    DateTimeFields(
                      wall: form.wall,
                      today: today,
                      error: form.timeError,
                      onDate: notifier.setDate,
                      onTime: notifier.setTime,
                    ),
                    RepeatPicker(
                      value: form.repeat,
                      onChanged: notifier.setRepeat,
                    ),
                    if (existing != null)
                      TextButton.icon(
                        onPressed: busy
                            ? null
                            : () => confirmAndDelete(existing),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.danger,
                        ),
                        icon: const Icon(AppIcons.delete),
                        label: const Text('Xóa lịch'),
                      ),
                  ],
                ),
              ),
            ),
          ),
          SubmitBar(
            busy: form.busy,
            error: short ? null : submitError,
            onSave: () => run(notifier.save),
            onRetry: retry,
          ),
        ],
      ),
    );
  }
}
