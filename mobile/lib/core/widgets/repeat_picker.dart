import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../format/date_labels.dart';
import '../recurrence/next_occurrence.dart';
import 'labeled_field.dart';

/// Bốn kiểu lặp dạng chip, tự xuống dòng khi hết chỗ.
class RepeatPicker extends StatelessWidget {
  const RepeatPicker({super.key, required this.value, required this.onChanged});

  final Repeat value;
  final ValueChanged<Repeat> onChanged;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: 'Lặp lại',
      child: Wrap(
        spacing: AppSizes.s8,
        runSpacing: AppSizes.s8,
        children: [
          for (final repeat in Repeat.values)
            _Choice(
              label: repeatLabel(repeat),
              selected: repeat == value,
              onTap: () => onChanged(repeat),
            ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.square(AppSizes.minTouch),
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
          backgroundColor: selected ? AppColors.brand : AppColors.chip,
          foregroundColor: selected ? AppColors.surface : AppColors.ink,
          side: BorderSide.none,
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
