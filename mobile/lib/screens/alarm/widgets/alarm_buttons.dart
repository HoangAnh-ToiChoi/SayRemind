import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';

class AlarmButtons extends StatelessWidget {
  const AlarmButtons({super.key, required this.onDone, required this.onSnooze});

  final VoidCallback onDone;
  final VoidCallback onSnooze;

  @override
  Widget build(BuildContext context) {
    const size = Size.fromHeight(AppSizes.alarmButtonHeight);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.rCard),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.s12,
      children: [
        FilledButton(
          onPressed: onDone,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.alarmBg,
            minimumSize: size,
            shape: shape,
            textStyle: AppText.title,
          ),
          child: const Text('Xong'),
        ),
        OutlinedButton(
          onPressed: onSnooze,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.alarmOutline),
            minimumSize: size,
            shape: shape,
            textStyle: AppText.button,
          ),
          child: const Text('Hoãn 10 phút', textAlign: TextAlign.center),
        ),
      ],
    );
  }
}
