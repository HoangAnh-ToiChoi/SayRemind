import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/permissions/app_permission.dart';
import '../../../core/permissions/permission_content.dart';
import '../../../core/permissions/request_permission.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

/// Từng quyền chưa bật: thiếu thì mất gì, và nút bật ngay.
class MissingPermissionsCard extends ConsumerWidget {
  const MissingPermissionsCard({super.key, required this.missing});

  final List<AppPermission> missing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(AppSizes.rPanel),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSizes.s8,
        children: [
          Text(
            'Còn ${missing.length} quyền chưa bật',
            style: text.titleSmall?.copyWith(color: AppColors.warningInk),
          ),
          for (final permission in missing)
            _MissingRow(
              content: permissionContent(permission),
              onEnable: () => requestPermission(context, ref, permission),
            ),
          Text(
            'Bấm Bật mà máy không hỏi nữa thì app sẽ mở thẳng phần cài đặt '
            'của điện thoại.',
            style: text.bodySmall?.copyWith(color: AppColors.warningInk),
          ),
        ],
      ),
    );
  }
}

class _MissingRow extends StatelessWidget {
  const _MissingRow({required this.content, required this.onEnable});

  final PermissionContent content;
  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSizes.s12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.rField),
      ),
      child: Row(
        spacing: AppSizes.s12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSizes.s4,
              children: [
                Text(content.name, style: text.titleSmall),
                Text(
                  content.consequence,
                  style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
                ),
              ],
            ),
          ),
          Semantics(
            // Nhiều nút "Bật" giống nhau: nói rõ bật quyền nào
            label: 'Bật ${content.name}',
            button: true,
            excludeSemantics: true,
            onTap: onEnable,
            child: FilledButton(
              onPressed: onEnable,
              style: FilledButton.styleFrom(
                minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
              ),
              child: const Text('Bật'),
            ),
          ),
        ],
      ),
    );
  }
}
