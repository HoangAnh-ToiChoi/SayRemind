import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/reminders/form/validate_reminder.dart';
import '../../../core/timezone/device_timezone.dart';
import '../../../core/widgets/revealed_banner.dart';
import '../../../theme/app_colors.dart';
import '../helpers/multi_slots.dart';
import '../helpers/voice_card.dart';
import '../providers/multi_create_provider.dart';
import 'note_field.dart';
import 'slot_row.dart';
import 'voice_buttons.dart';
import 'voice_sheet.dart';

/// Thẻ xác nhận một việc nhắc nhiều thứ trong tuần. Chỉ nút chính mới lưu.
class MultiConfirmSheet extends ConsumerWidget {
  const MultiConfirmSheet({
    super.key,
    required this.heard,
    required this.card,
    required this.onCancel,
    required this.onSaved,
  });

  final String heard;
  final CreateManyCard card;
  final VoidCallback onCancel;

  /// Số lịch vừa lưu.
  final ValueChanged<int> onSaved;

  InputDecoration _decoration(String label, [String? error]) => InputDecoration(
    labelText: label,
    errorText: error,
    counterText: '',
    fillColor: AppColors.background,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = multiCreateProvider(card);
    final form = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final clock = ref.watch(wallClockProvider);
    final text = Theme.of(context).textTheme;
    final count = form.selectedCount;
    final error = form.submitError;

    Future<void> save() async {
      FocusManager.instance.primaryFocus?.unfocus();
      if (await notifier.save() && context.mounted) onSaved(count);
    }

    return PopScope(
      canPop: !form.busy,
      child: VoiceSheet(
        heard: heard,
        buttons: VoiceButtons(
          secondaryLabel: 'Hủy',
          onSecondary: form.busy ? null : onCancel,
          primaryLabel: form.busy ? 'Đang lưu…' : saveManyLabel(count),
          onPrimary: form.busy || count == 0 ? null : save,
          busy: form.busy,
        ),
        children: [
          Text('Chốt các lịch này nhé?', style: text.titleLarge),
          if (error != null) RevealedBanner(message: error, onRetry: save),
          TextFormField(
            key: const Key('titleField'),
            initialValue: form.title,
            readOnly: form.busy,
            maxLength: titleMaxLength,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onChanged: notifier.setTitle,
            style: text.titleMedium,
            decoration: _decoration('Việc cần nhắc', form.titleError),
          ),
          Text('Lặp hằng tuần vào', style: text.labelMedium),
          for (final (index, slot) in form.slots.indexed)
            SlotRow(
              wall: clock.wallTimeOf(slot.at),
              selected: slot.selected,
              onToggle: form.busy ? null : () => notifier.toggle(index),
              onTime: (hour, minute) => notifier.setTime(index, hour, minute),
            ),
          if (count == 0)
            Text('Chọn ít nhất một dòng để lưu.', style: text.bodySmall),
          NoteField(
            note: form.note,
            readOnly: form.busy,
            onChanged: notifier.setNote,
            decoration: _decoration('Ghi chú (không bắt buộc)'),
          ),
        ],
      ),
    );
  }
}
