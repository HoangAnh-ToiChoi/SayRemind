import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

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
        minimumSize: const Size.fromHeight(AppSizes.buttonHeightBottom),
        shape: const StadiumBorder(),
        side: const BorderSide(color: AppColors.line),
      ),
      child: loading
          ? const Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSizes.s12,
              children: [
                SizedBox.square(
                  dimension: AppSizes.s20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                Flexible(child: Text('Đang đăng nhập…')),
              ],
            )
          : const Text('Tiếp tục với Google', textAlign: TextAlign.center),
    );
  }
}
