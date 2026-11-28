import 'package:flutter/material.dart';

import '../../theme/app_sizes.dart';

/// Hiện dần và trượt từ dưới lên một lần, lúc widget được dựng.
/// [order] càng lớn thì bắt đầu càng trễ, tạo cảm giác lần lượt.
class SlideIn extends StatelessWidget {
  const SlideIn({super.key, this.order = 0, required this.child});

  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    // Chặn độ trễ để mục cuối danh sách dài không phải chờ lâu
    final delay =
        AppSizes.motionStagger * order.clamp(0, AppSizes.motionStaggerMax);
    final total = AppSizes.motionSlow + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      // Phần đầu của đường cong là thời gian chờ, nên không cần Timer
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: Curves.easeOutCubic,
      ),
      builder: (context, value, child) => Opacity(
        opacity: value,
        // Trình đọc màn hình thấy nội dung ngay, không đợi hết chuyển động
        alwaysIncludeSemantics: true,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * AppSizes.slideDistance),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
