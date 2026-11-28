import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

/// Nhãn nằm trên ô nhập.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.child,
    this.hint,
  });

  final String label;
  final String? hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final extra = hint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.s8,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            style: text.labelMedium,
            children: [
              if (extra != null)
                TextSpan(
                  text: ' $extra',
                  style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
                ),
            ],
          ),
        ),
        child,
      ],
    );
  }
}
