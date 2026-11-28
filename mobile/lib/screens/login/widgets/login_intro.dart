import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_icons.dart';

const _benefits = [
  'AI tự hiểu ngày, giờ, kiểu lặp',
  'Bạn xem lại rồi mới lưu',
  'Tóm tắt lịch mỗi sáng',
];

/// Phần giới thiệu: biểu tượng, tiêu đề, mô tả và các lợi ích.
class LoginIntro extends StatelessWidget {
  const LoginIntro({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSizes.s20,
      children: [
        const _AppMark(),
        Semantics(
          header: true,
          child: Text('Nói một câu.\nNhớ đúng giờ.', style: text.headlineLarge),
        ),
        Text(
          'SayRemind ghi lịch hẹn từ giọng nói của bạn và kêu như báo thức '
          'khi tới giờ — kể cả lúc màn hình đang khóa.',
          style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
        ),
        Column(
          spacing: AppSizes.s12,
          children: [for (final benefit in _benefits) _Benefit(benefit)],
        ),
      ],
    );
  }
}

class _AppMark extends StatelessWidget {
  const _AppMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.appMark,
      height: AppSizes.appMark,
      decoration: BoxDecoration(
        color: AppColors.brand,
        borderRadius: BorderRadius.circular(AppSizes.rAppMark),
      ),
      child: const Icon(
        AppIcons.mic,
        size: AppSizes.appMarkIcon,
        color: AppColors.surface,
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSizes.s12,
      children: [
        const CircleAvatar(
          radius: AppSizes.benefitMarkRadius,
          backgroundColor: AppColors.brandSoft,
          child: Icon(
            AppIcons.check,
            size: AppSizes.s16,
            color: AppColors.brand,
          ),
        ),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    );
  }
}
