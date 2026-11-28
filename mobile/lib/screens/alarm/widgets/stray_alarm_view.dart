import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';

/// Chuông đang kêu mà không đọc được lịch: chỉ cần một nút tắt.
class StrayAlarmView extends StatelessWidget {
  const StrayAlarmView({super.key, required this.onSilence});

  final VoidCallback onSilence;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSizes.s16,
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Text(
                  'Chuông đang kêu nhưng không mở được lịch này.',
                  textAlign: TextAlign.center,
                  style: AppText.title.copyWith(color: AppColors.surface),
                ),
              ),
            ),
          ),
          FilledButton(
            onPressed: onSilence,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.alarmBg,
              minimumSize: const Size.fromHeight(AppSizes.alarmButtonHeight),
              textStyle: AppText.title,
            ),
            child: const Text('Tắt chuông'),
          ),
        ],
      ),
    );
  }
}
