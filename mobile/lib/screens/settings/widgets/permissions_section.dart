import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../constants/routes.dart';
import '../../../core/permissions/missing_permissions.dart';
import '../../../core/permissions/permissions_provider.dart';
import '../../../theme/app_sizes.dart';
import '../helpers/permission_hint.dart';
import 'missing_permissions_card.dart';
import 'settings_group.dart';

/// Thẻ các quyền còn thiếu (nếu có) và lối vào Kiểm tra báo thức.
class PermissionsSection extends ConsumerWidget {
  const PermissionsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissions = ref.watch(permissionsProvider);
    final granted = permissions.value;
    final missing = missingPermissions(granted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.s12,
      children: [
        if (missing.isNotEmpty) MissingPermissionsCard(missing: missing),
        SettingsGroup(
          children: [
            SettingsRow(
              label: allPermissionsLabel(granted, failed: permissions.hasError),
              onTap: () => context.push(Routes.alarmCheck),
            ),
          ],
        ),
      ],
    );
  }
}
