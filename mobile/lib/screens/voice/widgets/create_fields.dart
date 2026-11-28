import 'package:flutter/material.dart';

import '../../../core/reminders/form/reminder_form_provider.dart';
import '../../../core/reminders/form/reminder_form_state.dart';
import '../../../core/reminders/form/validate_reminder.dart';
import '../../../core/widgets/repeat_picker.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import 'note_field.dart';
import 'time_tile.dart';

/// Các ô của thẻ tạo: AI điền sẵn, người dùng sửa được từng ô.
class CreateFields extends StatelessWidget {
  const CreateFields({
    super.key,
    required this.form,
    required this.notifier,
    required this.today,
    required this.timeError,
  });

  final ReminderFormState form;
  final ReminderFormNotifier notifier;
  final DateTime today;
  final String? timeError;

  InputDecoration _decoration(String label, [String? error]) => InputDecoration(
    labelText: label,
    errorText: error,
    counterText: '',
    fillColor: AppColors.background,
  );

  @override
  Widget build(BuildContext context) {
    final busy = form.busy != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.s12,
      children: [
        TimeTile(
          wall: form.wall,
          today: today,
          error: timeError,
          onDate: notifier.setDate,
          onTime: notifier.setTime,
        ),
        TextFormField(
          key: const Key('titleField'),
          initialValue: form.title,
          readOnly: busy,
          maxLength: titleMaxLength,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onChanged: notifier.setTitle,
          style: Theme.of(context).textTheme.titleMedium,
          decoration: _decoration('Việc cần nhắc', form.titleError),
        ),
        RepeatPicker(value: form.repeat, onChanged: notifier.setRepeat),
        NoteField(
          note: form.note,
          readOnly: busy,
          onChanged: notifier.setNote,
          decoration: _decoration('Ghi chú (không bắt buộc)'),
        ),
      ],
    );
  }
}
