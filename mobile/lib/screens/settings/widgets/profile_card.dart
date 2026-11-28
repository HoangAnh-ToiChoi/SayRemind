import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/profile/profile_providers.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

/// Đang đăng nhập bằng tài khoản nào. Chưa biết tên (đang đọc, mất mạng) vẫn
/// hiện thẻ với chữ chung, không chặn màn.
class ProfileCard extends ConsumerWidget {
  const ProfileCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider).value;
    final text = Theme.of(context).textTheme;
    final name = profile?.fullName;
    final email = profile?.email;
    return Container(
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.rPanel),
      ),
      child: Row(
        spacing: AppSizes.s12,
        children: [
          const UserAvatar(size: AppSizes.profileAvatar),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSizes.s4,
              children: [
                Text(name ?? 'Tài khoản Google', style: text.titleMedium),
                if (email != null)
                  Text(
                    email,
                    style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
