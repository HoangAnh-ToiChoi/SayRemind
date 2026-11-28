import 'package:flutter/material.dart';

import '../../theme/app_sizes.dart';

/// Nút "Nhấn và nói": hành động chính của danh sách và màn tóm tắt.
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
      ),
      icon: const Icon(Icons.mic_none_rounded),
      label: const Text('Nhấn và nói'),
    );
  }
}
