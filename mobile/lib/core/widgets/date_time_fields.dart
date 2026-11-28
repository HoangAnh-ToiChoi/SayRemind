import 'package:flutter/material.dart';

import '../format/date_labels.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import 'labeled_field.dart';
import '../../theme/app_icons.dart';
import 'slide_in.dart';

// Chọn trước tối đa ngần này năm
const _yearsAhead = 5;

/// Bộ chọn giờ của hệ thống, luôn dạng 24 giờ.
Future<TimeOfDay?> pickTime24(BuildContext context, int hour, int minute) =>
    showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
      switchToInputEntryModeIcon: const Icon(AppIcons.keyboard),
      switchToTimerEntryModeIcon: const Icon(AppIcons.time),
      builder: (context, child) => SlideIn(
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );

/// Bộ chọn ngày của hệ thống.
Future<DateTime?> pickDate(
  BuildContext context,
  DateTime wall,
  DateTime today,
) {
  final selected = DateTime(wall.year, wall.month, wall.day);
  final first = DateTime(today.year, today.month, today.day);
  final last = DateTime(today.year + _yearsAhead, 12, 31);
  return showDatePicker(
    context: context,
    initialDate: selected,
    // Lịch đã lỡ có ngày trong quá khứ: bộ chọn vẫn phải chứa nó
    firstDate: selected.isBefore(first) ? selected : first,
    lastDate: selected.isAfter(last) ? selected : last,
    switchToInputEntryModeIcon: const Icon(AppIcons.edit),
    switchToCalendarEntryModeIcon: const Icon(AppIcons.calendar),
    builder: (_, child) => SlideIn(child: child ?? const SizedBox.shrink()),
  );
}

/// Hai ô ngày và giờ mở bộ chọn của hệ thống; lỗi giờ hiện ngay dưới hai ô.
class DateTimeFields extends StatelessWidget {
  const DateTimeFields({
    super.key,
    required this.wall,
    required this.today,
    required this.onDate,
    required this.onTime,
    this.error,
  });

  final DateTime wall;
  final DateTime today;
  final ValueChanged<DateTime> onDate;
  final void Function(int hour, int minute) onTime;
  final String? error;

  Future<void> _pickDate(BuildContext context) async {
    final picked = await pickDate(context, wall, today);
    if (picked != null) onDate(picked);
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await pickTime24(context, wall.hour, wall.minute);
    if (picked != null) onTime(picked.hour, picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final message = error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.s8,
      children: [
        Row(
          spacing: AppSizes.s12,
          children: [
            Expanded(
              child: _PickerField(
                label: 'Ngày',
                value: dateLabel(wall),
                hasError: message != null,
                onTap: () => _pickDate(context),
              ),
            ),
            Expanded(
              child: _PickerField(
                label: 'Giờ',
                value: timeLabel(wall),
                hasError: message != null,
                onTap: () => _pickTime(context),
              ),
            ),
          ],
        ),
        if (message != null)
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.danger),
            ),
          ),
      ],
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.hasError,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(AppSizes.rField);
    return LabeledField(
      label: label,
      child: Semantics(
        button: true,
        label: '$label $value',
        excludeSemantics: true,
        onTap: onTap,
        child: Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: shape,
            side: BorderSide(
              color: hasError ? AppColors.danger : AppColors.line,
            ),
          ),
          child: InkWell(
            borderRadius: shape,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(
                minHeight: AppSizes.inputHeight,
              ),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
              child: Text(value, style: Theme.of(context).textTheme.bodyLarge),
            ),
          ),
        ),
      ),
    );
  }
}
