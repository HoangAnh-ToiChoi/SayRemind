import 'package:flutter/material.dart';

import '../../theme/app_sizes.dart';
import 'status_banner.dart';

/// Không đọc được trạng thái quyền. Dùng ở màn hướng dẫn và Kiểm tra báo thức.
class PermissionsError extends StatelessWidget {
  const PermissionsError({super.key, required this.onRetry, this.onSkip});

  final VoidCallback onRetry;

  /// Có thì hiện thêm "Để sau".
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final skip = onSkip;
    return Column(
      spacing: AppSizes.s12,
      children: [
        StatusBanner(
          message: 'Không đọc được trạng thái quyền của máy.',
          onAction: onRetry,
        ),
        if (skip != null)
          TextButton(onPressed: skip, child: const Text('Để sau')),
      ],
    );
  }
}
