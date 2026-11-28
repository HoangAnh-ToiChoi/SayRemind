import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

/// Khung chờ cùng dáng với thẻ lịch.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key, this.titleWidth = 0.7});

  /// Bề rộng vạch tên lịch so với chỗ còn lại.
  final double titleWidth;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.s16),
        child: Row(
          spacing: AppSizes.s16,
          children: [
            const SizedBox(
              width: AppSizes.reminderTimeWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSizes.s8,
                children: [
                  _Bar(height: AppSizes.s16),
                  FractionallySizedBox(
                    widthFactor: 0.7,
                    child: _Bar(height: AppSizes.s12),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSizes.s8,
                children: [
                  FractionallySizedBox(
                    widthFactor: titleWidth,
                    child: const _Bar(height: AppSizes.s16),
                  ),
                  const FractionallySizedBox(
                    widthFactor: 0.3,
                    child: _Bar(height: AppSizes.s12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      color: AppColors.skeleton,
      borderRadius: BorderRadius.circular(AppSizes.s4),
    ),
  );
}

/// Trạng thái đang tải của danh sách.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Đang tải',
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSizes.s8,
        children: [
          SkeletonCard(),
          SkeletonCard(titleWidth: 0.55),
          SkeletonCard(titleWidth: 0.8),
          SkeletonCard(titleWidth: 0.45),
        ],
      ),
    );
  }
}
