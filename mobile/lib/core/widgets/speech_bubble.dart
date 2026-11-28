import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

/// Bong bóng câu người dùng đã nói, để họ đối chiếu với đề xuất.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble(this.heard, {super.key});

  final String heard;

  @override
  Widget build(BuildContext context) {
    const round = Radius.circular(AppSizes.rField);
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.s16,
          vertical: AppSizes.s12,
        ),
        decoration: const BoxDecoration(
          color: AppColors.chip,
          borderRadius: BorderRadius.only(
            topLeft: round,
            topRight: round,
            bottomRight: round,
            bottomLeft: Radius.circular(AppSizes.rBubbleTail),
          ),
        ),
        child: Text(
          'Bạn nói: “$heard”',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AppColors.inkSoft),
        ),
      ),
    );
  }
}
