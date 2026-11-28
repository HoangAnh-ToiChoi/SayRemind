import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../helpers/bold_segments.dart';

/// Chữ hướng dẫn, đoạn nằm giữa hai dấu ** in đậm.
class BoldText extends StatelessWidget {
  const BoldText(this.markup, {super.key, this.style});

  final String markup;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          for (final (text, bold) in boldSegments(markup))
            TextSpan(
              text: text,
              style: bold ? const TextStyle(fontWeight: FontWeight.w700) : null,
            ),
        ],
      ),
      style: style ?? Theme.of(context).textTheme.bodyMedium,
    );
  }
}

/// Các ý đánh số 1, 2, 3.
class GuidePoints extends StatelessWidget {
  const GuidePoints(this.points, {super.key});

  final List<String> points;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      spacing: AppSizes.s16,
      children: [
        for (final (index, point) in points.indexed)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSizes.s12,
            children: [
              CircleAvatar(
                radius: AppSizes.guideNumber / 2,
                backgroundColor: AppColors.brand,
                child: Text(
                  '${index + 1}',
                  textScaler: TextScaler.noScaling,
                  style: text.titleSmall?.copyWith(color: AppColors.surface),
                ),
              ),
              Expanded(child: BoldText(point)),
            ],
          ),
      ],
    );
  }
}
