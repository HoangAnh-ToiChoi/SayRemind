import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../constants/routes.dart';
import '../../../core/permissions/missing_permissions.dart';
import '../../../core/permissions/permissions_provider.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';

/// Ảnh tài khoản, chạm để vào Cài đặt; chấm số báo còn quyền chưa bật.
class AvatarButton extends ConsumerWidget {
  const AvatarButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final missing = missingPermissions(ref.watch(permissionsProvider).value)
        .length;
    const label = 'Tài khoản và cài đặt';
    return IconButton(
      tooltip: missing == 0 ? label : '$label, còn $missing quyền chưa bật',
      onPressed: () => context.push(Routes.settings),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(
        width: AppSizes.avatar,
        height: AppSizes.avatar,
      ),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const UserAvatar(),
          if (missing > 0)
            Positioned(
              top: -AppSizes.s4,
              right: -AppSizes.s4,
              child: _Badge(missing),
            ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: AppSizes.badge,
        height: AppSizes.badge,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.warning,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.background, width: 2),
        ),
        child: Text(
          '$count',
          textScaler: TextScaler.noScaling,
          style: AppText.badge.copyWith(color: AppColors.surface),
        ),
      ),
    );
  }
}
