import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_text.dart';
import '../profile/profile_providers.dart';

/// Ảnh Google tròn; chưa có, đang tải hoặc tải hỏng thì hiện chữ cái đầu.
class UserAvatar extends ConsumerWidget {
  const UserAvatar({super.key, this.size = AppSizes.avatar});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider).value;
    final url = profile?.avatarUrl;
    final initial = profile?.initial;
    final fallback = Center(
      child: initial == null
          ? const Icon(AppIcons.person, color: AppColors.brandStrong)
          // Chữ nằm trong vòng tròn cỡ cố định nên không phóng theo cỡ chữ
          : Text(
              initial,
              textScaler: TextScaler.noScaling,
              style: AppText.title.copyWith(color: AppColors.brandStrong),
            ),
    );
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: ClipOval(
          child: ColoredBox(
            color: AppColors.brandSoft,
            child: url == null
                ? fallback
                : Image(
                    image: ref.watch(avatarImageProvider)(url),
                    fit: BoxFit.cover,
                    frameBuilder: (_, child, frame, _) =>
                        frame == null ? fallback : child,
                    errorBuilder: (_, _, _) => fallback,
                  ),
          ),
        ),
      ),
    );
  }
}
