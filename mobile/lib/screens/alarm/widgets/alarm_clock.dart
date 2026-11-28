import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_icons.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';

/// Vòng chuông trắng viền xanh, giờ ở giữa. Dùng khi màn đủ chỗ.
class AlarmRing extends StatelessWidget {
  const AlarmRing(this.time, {super.key});

  final String time;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.alarmRing,
      height: AppSizes.alarmRing,
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.brandRing,
          width: AppSizes.alarmRingBorder,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSizes.s4,
        children: [
          const Icon(
            AppIcons.ringing,
            size: AppSizes.s32,
            color: AppColors.brand,
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              time,
              style: AppText.alarmTime.copyWith(color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// Chỉ còn giờ, cho màn thấp.
class CompactAlarmTime extends StatelessWidget {
  const CompactAlarmTime(this.time, {super.key});

  final String time;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        time,
        style: AppText.alarmTimeCompact.copyWith(color: AppColors.ink),
      ),
    );
  }
}
