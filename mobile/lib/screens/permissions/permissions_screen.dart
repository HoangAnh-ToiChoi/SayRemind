import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../constants/routes.dart';
import '../../core/permissions/app_permission.dart';
import '../../core/permissions/permissions_provider.dart';
import '../../core/permissions/request_permission.dart';
import '../../theme/app_sizes.dart';
import '../../core/widgets/permissions_error.dart';
import 'widgets/permission_step.dart';
import 'widgets/step_progress.dart';
import 'widgets/step_skeleton.dart';
import '../../core/widgets/slide_in.dart';

/// Hướng dẫn bật từng quyền, mỗi quyền một bước.
class PermissionsScreen extends ConsumerStatefulWidget {
  const PermissionsScreen({super.key});

  @override
  ConsumerState<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends ConsumerState<PermissionsScreen> {
  var _index = 0;
  var _leaving = false;

  void _next() {
    if (_index < AppPermission.values.length - 1) {
      setState(() => _index++);
      return;
    }
    unawaited(_leave());
  }

  // Xong phần quyền thì sang hướng dẫn cách dùng, nếu chưa xem
  Future<void> _leave() async {
    if (_leaving) return;
    _leaving = true;
    final store = ref.read(guideStoreProvider);
    unawaited(store.markSeen());
    final seen = await store.isUsageSeen();
    if (mounted) context.go(seen ? Routes.home : Routes.guide);
  }

  @override
  Widget build(BuildContext context) {
    final permissions = ref.watch(permissionsProvider);
    final permission = AppPermission.values[_index];
    final granted = permissions.value;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSizes.s24,
            children: [
              StepProgress(current: _index, total: AppPermission.values.length),
              Expanded(
                child: switch (permissions) {
                  _ when granted != null => SlideIn(
                    // Mỗi bước một khóa: sang bước mới thì trượt lên lại
                    key: ValueKey(permission),
                    child: PermissionStep(
                      permission: permission,
                      granted: granted[permission] ?? false,
                      onRequest: () =>
                          requestPermission(context, ref, permission),
                      onNext: _next,
                    ),
                  ),
                  AsyncError() => PermissionsError(
                    onRetry: ref.read(permissionsProvider.notifier).reload,
                    onSkip: _next,
                  ),
                  _ => const StepSkeleton(),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
