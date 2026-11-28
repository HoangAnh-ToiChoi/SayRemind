import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

/// Thẻ trượt đáy: phần nội dung cuộn được, hàng nút luôn nằm trong tầm tay,
/// kể cả khi bàn phím đang mở.
class VoiceSheet extends StatelessWidget {
  const VoiceSheet({
    super.key,
    required this.heard,
    required this.children,
    required this.buttons,
  });

  /// Câu người dùng đã nói, để họ đối chiếu với đề xuất.
  final String heard;
  final List<Widget> children;
  final Widget buttons;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Material(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSizes.rSheet),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.screenPadding,
                  AppSizes.s16,
                  AppSizes.screenPadding,
                  AppSizes.s8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSizes.s16,
                  children: [
                    Text(
                      'Bạn nói: "$heard"',
                      style: text.bodySmall?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                    ...children,
                  ],
                ),
              ),
            ),
            buttons,
          ],
        ),
      ),
    );
  }
}
