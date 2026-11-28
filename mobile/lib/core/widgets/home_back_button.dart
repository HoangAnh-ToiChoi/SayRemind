import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../constants/routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

final _round = IconButton.styleFrom(
  backgroundColor: AppColors.surface,
  foregroundColor: AppColors.ink,
  fixedSize: const Size.square(AppSizes.roundButton),
);

/// Nút quay lại tròn trên nền trắng. Màn mở thẳng từ thông báo hay liên kết thì
/// thành nút về trang chủ.
Widget homeBackButton(BuildContext context) {
  if (ModalRoute.canPopOf(context) ?? false) {
    return Center(child: BackButton(style: _round));
  }
  return roundBackButton(
    tooltip: 'Về trang chủ',
    onPressed: () => context.go(Routes.home),
  );
}

Widget roundBackButton({
  required String tooltip,
  required VoidCallback onPressed,
}) => Center(
  child: IconButton(
    icon: const BackButtonIcon(),
    tooltip: tooltip,
    onPressed: onPressed,
    style: _round,
  ),
);
