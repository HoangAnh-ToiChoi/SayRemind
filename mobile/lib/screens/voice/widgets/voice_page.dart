import 'package:flutter/material.dart';

import '../../../theme/app_sizes.dart';
import '../../../theme/app_icons.dart';

/// Khung các bước chưa có thẻ: nút đóng, nội dung cuộn được ở giữa, nút đáy.
class VoicePage extends StatelessWidget {
  const VoicePage({
    super.key,
    required this.onClose,
    required this.children,
    this.footer,
  });

  final VoidCallback onClose;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8),
            child: IconButton(
              tooltip: 'Đóng',
              onPressed: onClose,
              icon: const Icon(AppIcons.close),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSizes.s16,
                children: children,
              ),
            ),
          ),
        ),
        ?footer,
      ],
    );
  }
}
