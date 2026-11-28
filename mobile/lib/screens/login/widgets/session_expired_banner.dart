import 'package:flutter/material.dart';

import '../../../core/widgets/status_banner.dart';
import '../../../theme/app_icons.dart';

class SessionExpiredBanner extends StatelessWidget {
  const SessionExpiredBanner({super.key});

  @override
  Widget build(BuildContext context) => const StatusBanner(
    title: 'Phiên đăng nhập đã hết hạn',
    message: 'Báo thức đã đặt vẫn kêu. Đăng nhập lại để đồng bộ.',
    kind: StatusKind.warning,
    icon: AppIcons.exactTime,
  );
}
