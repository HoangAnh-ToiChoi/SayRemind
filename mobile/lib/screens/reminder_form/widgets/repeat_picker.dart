import 'package:flutter/material.dart';

import '../../../core/format/date_labels.dart';
import '../../../core/recurrence/next_occurrence.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import 'labeled_field.dart';

/// Bốn kiểu lặp, lưới 2×2.
class RepeatPicker extends StatelessWidget {
  const RepeatPicker({super.key, required this.value, required this.onChanged});

  final Repeat value;
  final ValueChanged<Repeat> onChanged;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: 'Lặp lại',
      child: Column(
        spacing: AppSizes.s8,
        children: [
          for (var row = 0; row < Repeat.values.length; row += 2)
            Row(
              spacing: AppSizes.s8,
              children: [
                for (final repeat in Repeat.values.skip(row).take(2))
                  Expanded(
                    child: _Choice(
                      label: repeatLabel(repeat),
                      selected: repeat == value,
                      onTap: () => onChanged(repeat),
                    ),
                  ),
              ],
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
          minimumSize: const Size.fromHeight(AppSizes.minTouch),
          padding: const EdgeInsets.all(AppSizes.s8),
          backgroundColor: selected ? AppColors.brandSoft : AppColors.surface,
          foregroundColor: selected ? AppColors.brandStrong : AppColors.ink,
          side: BorderSide(
            color: selected ? AppColors.brand : AppColors.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
