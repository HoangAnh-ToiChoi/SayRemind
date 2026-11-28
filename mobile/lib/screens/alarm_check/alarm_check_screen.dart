import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/permissions/app_permission.dart';
import '../../core/permissions/permission_content.dart';
import '../../core/permissions/permissions_provider.dart';
import '../../core/permissions/request_permission.dart';
import '../../core/widgets/home_back_button.dart';
import '../../core/widgets/permissions_error.dart';
import '../../theme/app_sizes.dart';
import 'widgets/permission_row.dart';
import 'widgets/permission_rows_skeleton.dart';
import 'widgets/test_alarm_button.dart';

class AlarmCheckScreen extends ConsumerWidget {
  const AlarmCheckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissions = ref.watch(permissionsProvider);
    final granted = permissions.value;

    return Scaffold(
      appBar: AppBar(
        leading: homeBackButton(context),
        title: const Text('Kiểm tra báo thức'),
      ),
      bottomNavigationBar: const TestAlarmButton(),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        children: switch (permissions) {
          _ when granted != null => [
            Text(permissionSummary(granted)),
            const SizedBox(height: AppSizes.s16),
            for (final permission in AppPermission.values)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.s8),
                child: PermissionRow(
                  permission: permission,
                  granted: granted[permission] ?? false,
                  onEnable: () => requestPermission(context, ref, permission),
                ),
              ),
          ],
          AsyncError() => [
            PermissionsError(
              onRetry: ref.read(permissionsProvider.notifier).reload,
            ),
          ],
          _ => const [PermissionRowsSkeleton()],
        },
      ),
    );
  }
}
