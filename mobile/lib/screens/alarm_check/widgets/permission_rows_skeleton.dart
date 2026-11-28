import 'package:flutter/material.dart';

import '../../../core/permissions/app_permission.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

class PermissionRowsSkeleton extends StatelessWidget {
  const PermissionRowsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Đang kiểm tra quyền',
      child: Column(
        spacing: AppSizes.s8,
        children: [
          for (final _ in AppPermission.values)
            Container(
              height: AppSizes.skeletonRow,
              decoration: BoxDecoration(
                color: AppColors.skeleton,
                borderRadius: BorderRadius.circular(AppSizes.rField),
              ),
            ),
        ],
      ),
    );
  }
}
