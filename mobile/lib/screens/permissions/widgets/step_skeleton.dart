import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

/// Khung chờ trong lúc hỏi máy quyền nào đã bật.
class StepSkeleton extends StatelessWidget {
  const StepSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget block(double height, double widthFactor) => FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.skeleton,
          borderRadius: BorderRadius.circular(AppSizes.rButton),
        ),
      ),
    );
    return Semantics(
      label: 'Đang kiểm tra quyền',
      child: Align(
        alignment: Alignment.topLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: AppSizes.s16,
          children: [
            block(AppSizes.skeletonRow, 0.25),
            block(AppSizes.s32, 0.75),
            block(AppSizes.s20, 1),
            block(AppSizes.s20, 0.6),
          ],
        ),
      ),
    );
  }
}
