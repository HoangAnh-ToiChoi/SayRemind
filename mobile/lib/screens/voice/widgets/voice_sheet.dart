import 'package:flutter/material.dart';

import '../../../core/widgets/slide_in.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

/// Hộp giữa màn hình: phần nội dung cuộn được, hàng nút luôn nằm trong tầm tay,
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
    return Center(
      child: SlideIn(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.s16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.modalMaxWidth),
            child: Material(
              color: AppColors.surface,
              elevation: AppSizes.s8,
              clipBehavior: Clip.antiAlias,
              borderRadius: BorderRadius.circular(AppSizes.rSheet),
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
          ),
        ),
      ),
    );
  }
}
