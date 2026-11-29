import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

// Cùng hệ tọa độ 108x108 với icon launcher; chỉ lấy phần nhìn thấy 72x72
const _visible = Rect.fromLTWH(18, 18, 72, 72);
const _corner = Radius.circular(20);

/// Dấu hiệu của app: chuông có sóng âm. Vẽ tay nên không cần file ảnh.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = AppSizes.logoMark});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: AppLogoPainter());
}

class AppLogoPainter extends CustomPainter {
  AppLogoPainter() : background = AppColors.brand;

  // Giữ lại để biết khi nào người dùng vừa đổi màu và phải vẽ lại
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / _visible.width, size.height / _visible.height)
      ..translate(-_visible.left, -_visible.top)
      ..drawRRect(
        RRect.fromRectAndRadius(_visible, _corner),
        Paint()..color = background,
      );
    final fill = Paint()..color = AppColors.surface;
    canvas
      ..drawPath(_bell(), fill)
      ..drawCircle(const Offset(54, 76), 5.5, fill)
      ..drawPath(
        _waves(),
        Paint()
          ..color = AppColors.surface
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      )
      ..restore();
  }

  Path _bell() => Path()
    ..moveTo(54, 30)
    ..cubicTo(43.5, 30, 37, 38.2, 37, 48.5)
    ..lineTo(37, 60)
    ..lineTo(31.5, 68.5)
    ..lineTo(76.5, 68.5)
    ..lineTo(71, 60)
    ..lineTo(71, 48.5)
    ..cubicTo(71, 38.2, 64.5, 30, 54, 30)
    ..close();

  Path _waves() => Path()
    ..moveTo(28, 42)
    ..relativeCubicTo(-3.6, 6.5, -3.6, 13.5, 0, 20)
    ..moveTo(80, 42)
    ..relativeCubicTo(3.6, 6.5, 3.6, 13.5, 0, 20);

  @override
  bool shouldRepaint(AppLogoPainter oldDelegate) =>
      oldDelegate.background != background;
}
