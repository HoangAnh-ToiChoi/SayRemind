import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

/// "Cấp quyền · 1/5" và mỗi bước một chấm; chấm đang làm dài ra.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.current, required this.total});

  /// Bước đang làm, đếm từ 0.
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Bước ${current + 1} trên $total',
      excludeSemantics: true,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSizes.s12,
        runSpacing: AppSizes.s8,
        children: [
          Text(
            'Cấp quyền · ${current + 1}/$total',
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(color: AppColors.inkMuted),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSizes.s4,
            children: [
              for (var index = 0; index < total; index++)
                AnimatedContainer(
                  duration: AppSizes.motion(context, AppSizes.motionFast),
                  width: index == current
                      ? AppSizes.progressDotActive
                      : AppSizes.progressDot,
                  height: AppSizes.progressDot,
                  decoration: BoxDecoration(
                    color: index <= current
                        ? AppColors.brand
                        : AppColors.lineStrong,
                    borderRadius: BorderRadius.circular(AppSizes.rPill),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
