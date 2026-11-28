// Thao tác ngay trên danh sách: gọi provider, lỗi thì báo kèm nút thử lại.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/date_labels.dart';
import '../../../core/reminders/reminders_provider.dart';
import '../../../core/widgets/delete_confirm_dialog.dart';
import '../../../services/api_exception.dart';
import '../helpers/group_reminders.dart';

Future<void> markReminderDone(BuildContext context, WidgetRef ref, String id) {
  final notifier = ref.read(remindersProvider.notifier);
  return _run(ScaffoldMessenger.of(context), () => notifier.markDone(id));
}

Future<void> deleteReminderWithConfirm(
  BuildContext context,
  WidgetRef ref,
  ReminderEntry entry,
) async {
  final notifier = ref.read(remindersProvider.notifier);
  final messenger = ScaffoldMessenger.of(context);
  final confirmed = await confirmDeleteReminder(
    context,
    title: entry.reminder.title,
    when: fullDateTimeLabel(entry.wall),
    repeat: entry.reminder.repeat,
  );
  if (confirmed) {
    await _run(messenger, () => notifier.remove(entry.reminder.id));
  }
}

Future<void> _run(
  ScaffoldMessengerState messenger,
  Future<void> Function() action,
) async {
  try {
    await action();
  } on ApiException catch (error) {
    if (!messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(error.message),
          action: SnackBarAction(
            label: 'Thử lại',
            onPressed: () => _run(messenger, action),
          ),
        ),
      );
  }
}
