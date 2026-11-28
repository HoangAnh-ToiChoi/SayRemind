import 'package:flutter/material.dart';

import '../../../core/permissions/app_permission.dart';
import '../../../core/permissions/permission_content.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

/// Biểu tượng trạng thái, tên, lý do và nút Bật.
class PermissionRow extends StatelessWidget {
  const PermissionRow({
    super.key,
    required this.permission,
    required this.granted,
    required this.onEnable,
  });

  final AppPermission permission;
  final bool granted;
  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    final content = permissionContent(permission);
    final status = permissionStatusView(granted: granted);
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.s16),
        child: Row(
          spacing: AppSizes.s12,
          children: [
            CircleAvatar(
              backgroundColor: granted
                  ? AppColors.successSoft
                  : AppColors.warningSoft,
              child: Icon(
                status.icon,
                color: granted ? AppColors.success : AppColors.warning,
                semanticLabel: status.label,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSizes.s4,
                children: [
                  Text(content.name, style: text.titleSmall),
                  Text(
                    content.reason,
                    style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
                  ),
                ],
              ),
            ),
            if (status.canEnable)
              OutlinedButton(
                onPressed: onEnable,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                ),
                child: const Text('Bật'),
              ),
          ],
        ),
      ),
    );
  }
}
