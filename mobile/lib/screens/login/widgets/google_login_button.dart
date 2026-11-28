import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';

/// Nút viên thuốc nền trắng; đang chạy thì khóa và hiện vòng quay.
class GoogleLoginButton extends StatelessWidget {
  const GoogleLoginButton({
    super.key,
    required this.loading,
    required this.onPressed,
  });

  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: loading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.ink,
        disabledBackgroundColor: AppColors.surface,
        disabledForegroundColor: AppColors.inkMuted,
        minimumSize: const Size.fromHeight(AppSizes.pillButtonHeight),
        padding: const EdgeInsets.all(AppSizes.s8),
        side: const BorderSide(color: AppColors.lineStrong),
        textStyle: AppText.subtitle,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSizes.s12,
        children: [
          if (loading)
            const SizedBox.square(
              dimension: AppSizes.s20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            const _GooglePlaceholder(),
          Flexible(
            child: Text(
              loading ? 'Đang đăng nhập…' : 'Tiếp tục với Google',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

/// Chữ "G" giữ chỗ trung tính: không tự vẽ logo của Google.
class _GooglePlaceholder extends StatelessWidget {
  const _GooglePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: CircleAvatar(
        radius: AppSizes.guideNumber / 2,
        backgroundColor: AppColors.chip,
        child: Text(
          'G',
          textScaler: TextScaler.noScaling,
          style: AppText.bodyStrong,
        ),
      ),
    );
  }
}
