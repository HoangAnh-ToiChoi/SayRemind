import 'package:flutter/material.dart';

import '../../../core/permissions/app_permission.dart';
import '../../../core/permissions/permission_content.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_icons.dart';

class PermissionStep extends StatelessWidget {
  const PermissionStep({
    super.key,
    required this.permission,
    required this.granted,
    required this.onRequest,
    required this.onNext,
  });

  final AppPermission permission;
  final bool granted;
  final VoidCallback onRequest;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final content = permissionContent(permission);
    final text = Theme.of(context).textTheme;
    const size = Size.fromHeight(AppSizes.buttonHeightBottom);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSizes.s16,
              children: [
                _Mark(icon: content.icon, granted: granted),
                Semantics(
                  header: true,
                  child: Text(content.title, style: text.headlineSmall),
                ),
                Text(content.reason, style: text.bodyMedium),
                Text(
                  granted ? 'Quyền này đã bật.' : content.howTo,
                  style: text.bodyMedium?.copyWith(
                    color: granted ? AppColors.success : AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSizes.s16),
        FilledButton(
          onPressed: granted ? onNext : onRequest,
          style: FilledButton.styleFrom(minimumSize: size),
          child: Text(granted ? 'Tiếp tục' : content.actionLabel),
        ),
        // Giữ chỗ để nút chính không nhảy khi quyền vừa bật
        Visibility.maintain(
          visible: !granted,
          child: TextButton(onPressed: onNext, child: const Text('Để sau')),
        ),
      ],
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.icon, required this.granted});

  final IconData icon;
  final bool granted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.appMark,
      height: AppSizes.appMark,
      decoration: BoxDecoration(
        color: granted ? AppColors.successSoft : AppColors.brandSoft,
        borderRadius: BorderRadius.circular(AppSizes.rAppMark),
      ),
      child: Icon(
        granted ? AppIcons.check : icon,
        size: AppSizes.appMarkIcon,
        color: granted ? AppColors.success : AppColors.brandStrong,
      ),
    );
  }
}
