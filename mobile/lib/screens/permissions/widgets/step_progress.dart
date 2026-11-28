import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

/// Mỗi bước một vạch; vạch đã qua và đang làm tô màu nhấn.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.current, required this.total});

  /// Bước đang làm, đếm từ 0.
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Bước ${current + 1} trên $total',
      child: Row(
        spacing: AppSizes.s8,
        children: [
          for (var index = 0; index < total; index++)
            Expanded(
              child: AnimatedContainer(
                duration: AppSizes.motion(context, AppSizes.motionFast),
                height: AppSizes.s4,
                decoration: BoxDecoration(
                  color: index <= current ? AppColors.brand : AppColors.line,
                  borderRadius: BorderRadius.circular(AppSizes.rPill),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
