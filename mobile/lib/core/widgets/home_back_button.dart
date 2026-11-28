import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../constants/routes.dart';

/// Nút về trang chủ cho màn mở thẳng từ thông báo hay liên kết. null khi còn
/// màn phía sau: AppBar tự đặt nút quay lại thường.
Widget? homeBackButton(BuildContext context) {
  if (ModalRoute.canPopOf(context) ?? false) return null;
  return IconButton(
    icon: const BackButtonIcon(),
    tooltip: 'Về trang chủ',
    onPressed: () => context.go(Routes.home),
  );
}
