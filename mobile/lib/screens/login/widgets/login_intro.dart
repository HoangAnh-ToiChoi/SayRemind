import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';
import '../../../theme/app_theme.dart';

/// Minh họa trên nền xanh: một câu nói thành một lịch nhắc.
class LoginIntro extends StatelessWidget {
  const LoginIntro({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const round = Radius.circular(AppSizes.rPanel);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSizes.s12,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            padding: const EdgeInsets.all(AppSizes.s16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              boxShadow: AppTheme.softShadow,
              borderRadius: BorderRadius.only(
                topLeft: round,
                topRight: round,
                bottomLeft: round,
                bottomRight: Radius.circular(AppSizes.rBubbleTail),
              ),
            ),
            child: Text('“Tối nay 8h nhắc tui đi ăn”', style: text.bodyMedium),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(right: AppSizes.s24),
          padding: const EdgeInsets.all(AppSizes.s16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            boxShadow: AppTheme.softShadow,
            borderRadius: BorderRadius.circular(AppSizes.rPanel),
          ),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSizes.s16,
            runSpacing: AppSizes.s4,
            children: [
              Text(
                '20:00',
                style: AppText.demoTime.copyWith(color: AppColors.brand),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Đi ăn', style: text.titleSmall),
                  Text(
                    'Hôm nay · Một lần',
                    style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
