import 'package:flutter/material.dart';

import '../../../core/permissions/app_permission.dart';
import '../../../core/permissions/permission_content.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_icons.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';
import '../../../theme/app_theme.dart';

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.s8,
      children: [
        Expanded(
          child: _Card(content: content, granted: granted),
        ),
        const SizedBox.shrink(),
        FilledButton(
          onPressed: granted ? onNext : onRequest,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSizes.pillButtonHeight),
            textStyle: AppText.subtitle,
          ),
          child: Text(granted ? 'Tiếp tục' : content.actionLabel),
        ),
        // Giữ chỗ để nút chính không nhảy khi quyền vừa bật
        Visibility.maintain(
          visible: !granted,
          child: TextButton(
            onPressed: onNext,
            style: TextButton.styleFrom(foregroundColor: AppColors.inkMuted),
            child: const Text('Để sau'),
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.content, required this.granted});

  final PermissionContent content;
  final bool granted;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.rHero),
        boxShadow: AppTheme.softShadow,
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSizes.s16,
            children: [
              _Mark(icon: content.icon, granted: granted),
              Semantics(
                header: true,
                child: Text(
                  content.title,
                  textAlign: TextAlign.center,
                  style: text.headlineSmall,
                ),
              ),
              Text(
                content.reason,
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
              ),
              Text(
                granted ? 'Quyền này đã bật.' : content.howTo,
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(
                  color: granted ? AppColors.success : AppColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.icon, required this.granted});

  final IconData icon;
  final bool granted;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: AppSizes.stepMark / 2,
      backgroundColor: granted ? AppColors.successSoft : AppColors.brandSoft,
      child: Icon(
        granted ? AppIcons.check : icon,
        size: AppSizes.stepMarkIcon,
        color: granted ? AppColors.success : AppColors.brand,
      ),
    );
  }
}
