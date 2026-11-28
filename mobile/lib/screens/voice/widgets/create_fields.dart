import 'package:flutter/material.dart';

import '../../../core/reminders/form/reminder_form_provider.dart';
import '../../../core/reminders/form/reminder_form_state.dart';
import '../../../core/reminders/form/validate_reminder.dart';
import '../../../core/widgets/date_time_fields.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/repeat_picker.dart';
import '../../../theme/app_sizes.dart';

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

  @override
  Widget build(BuildContext context) {
    final busy = form.busy != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.s16,
      children: [
        LabeledField(
          label: 'Nội dung',
          child: TextFormField(
            key: const Key('titleField'),
            initialValue: form.title,
            readOnly: busy,
            maxLength: titleMaxLength,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onChanged: notifier.setTitle,
            decoration: InputDecoration(
              errorText: form.titleError,
              counterText: '',
            ),
          ),
        ),
        DateTimeFields(
          wall: form.wall,
          today: today,
          error: timeError,
          onDate: notifier.setDate,
          onTime: notifier.setTime,
        ),
        RepeatPicker(value: form.repeat, onChanged: notifier.setRepeat),
        LabeledField(
          label: 'Ghi chú',
          hint: '(không bắt buộc)',
          child: TextFormField(
            key: const Key('noteField'),
            initialValue: form.note,
            readOnly: busy,
            maxLength: noteMaxLength,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            onChanged: notifier.setNote,
            decoration: const InputDecoration(counterText: ''),
          ),
        ),
      ],
    );
  }
}
