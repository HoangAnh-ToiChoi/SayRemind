import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';
import '../constants/guide_copy.dart';
import 'guide_text.dart';

/// Khung một trang hướng dẫn: đầu trang, phần cuộn được, nút đáy.
class GuidePage extends StatelessWidget {
  const GuidePage({
    super.key,
    required this.number,
    required this.content,
    required this.illustration,
    required this.onNext,
    this.onSkip,
  });

  /// Đếm từ 1.
  final int number;
  final GuideText content;
  final List<Widget> illustration;
  final VoidCallback onNext;

  /// null ở trang cuối: không còn gì để bỏ qua.
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final skip = onSkip;
    return Padding(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSizes.s12,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Cách dùng · $number/$guidePageCount',
                    style: text.titleSmall?.copyWith(color: AppColors.inkMuted),
                  ),
                ),
                if (skip != null)
                  TextButton(
                    onPressed: skip,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.inkMuted,
                    ),
                    child: const Text('Bỏ qua'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSizes.s16,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      content.title,
                      style: AppText.headline.copyWith(color: AppColors.ink),
                    ),
                  ),
                  ...illustration,
                  GuidePoints(content.points),
                ],
              ),
            ),
          ),
          FilledButton(
            onPressed: onNext,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.pillButtonHeight),
              textStyle: AppText.subtitle,
            ),
            child: Text(onSkip == null ? 'Bắt đầu dùng' : 'Tiếp theo'),
          ),
        ],
      ),
    );
  }
}
