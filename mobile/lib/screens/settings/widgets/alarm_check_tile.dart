import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../constants/routes.dart';
import '../../../core/permissions/permissions_provider.dart';
import '../../../theme/app_colors.dart';
import '../helpers/permission_hint.dart';
import '../../../theme/app_icons.dart';

/// Lối vào Kiểm tra báo thức, báo ngay còn mấy quyền chưa bật.
class AlarmCheckTile extends ConsumerWidget {
  const AlarmCheckTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissions = ref.watch(permissionsProvider);
    final hint = permissionHint(
      permissions.value,
      failed: permissions.hasError,
    );
    final warn = hint.needsAction;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: () => context.push(Routes.alarmCheck),
        leading: Icon(
          warn ? AppIcons.error : AppIcons.alarm,
          color: warn ? AppColors.warning : AppColors.brand,
        ),
        title: const Text('Kiểm tra báo thức'),
        subtitle: Text(
          hint.text,
          style: TextStyle(color: warn ? AppColors.warning : null),
        ),
        trailing: const Icon(AppIcons.next),
      ),
    );
  }
}
