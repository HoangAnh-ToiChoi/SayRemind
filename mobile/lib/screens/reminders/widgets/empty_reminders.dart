import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_icons.dart';

class EmptyReminders extends StatelessWidget {
  const EmptyReminders({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSizes.s16,
        children: [
          const CircleAvatar(
            radius: AppSizes.emptyMarkRadius,
            backgroundColor: AppColors.brandSoft,
            child: Icon(
              AppIcons.mic,
              size: AppSizes.emptyMarkIcon,
              color: AppColors.brand,
            ),
          ),
          Text(
            'Bạn chưa có lịch nào',
            textAlign: TextAlign.center,
            style: text.titleLarge,
          ),
          Text(
            'Bấm phía dưới để sắp xếp thời gian của bạn nhé.',
            textAlign: TextAlign.center,
            style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}
