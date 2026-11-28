import 'package:flutter/material.dart';

import '../../theme/app_icons.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_text.dart';

/// Nút "Nhấn để nói": hành động chính của danh sách và màn tóm tắt.
class MicButton extends StatelessWidget {
  const MicButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size.fromHeight(AppSizes.micButtonHeight),
        textStyle: AppText.subtitle,
        iconSize: AppSizes.s24,
      ),
      icon: const Icon(AppIcons.mic),
      label: const Text('Nhấn để nói'),
    );
  }
}
