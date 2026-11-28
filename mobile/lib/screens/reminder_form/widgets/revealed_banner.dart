import 'package:flutter/material.dart';

import '../../../core/widgets/status_banner.dart';
import '../../../theme/app_sizes.dart';

/// Banner lỗi nằm trong vùng cuộn: vừa hiện thì cuộn tới để người dùng thấy.
class RevealedBanner extends StatefulWidget {
  const RevealedBanner({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  State<RevealedBanner> createState() => _RevealedBannerState();
}

class _RevealedBannerState extends State<RevealedBanner> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        duration: AppSizes.motion(context, AppSizes.motionFast),
      );
    });
  }

  @override
  Widget build(BuildContext context) =>
      StatusBanner(message: widget.message, onAction: widget.onRetry);
}
