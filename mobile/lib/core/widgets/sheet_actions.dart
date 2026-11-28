import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_text.dart';

/// Hàng nút của hộp và thẻ: nút phụ xám 1 phần, nút chính 2 phần, viên thuốc.
class SheetActions extends StatelessWidget {
  const SheetActions({
    super.key,
    required this.secondaryLabel,
    required this.onSecondary,
    required this.primaryLabel,
    required this.onPrimary,
    this.busy = false,
    this.danger = false,
  });

  final String secondaryLabel;

  /// null thì nút bị khóa.
  final VoidCallback? onSecondary;
  final String primaryLabel;

  /// null thì nút bị khóa.
  final VoidCallback? onPrimary;
  final bool busy;

  /// Nút chính làm việc không lấy lại được.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final short =
        MediaQuery.sizeOf(context).height < AppSizes.shortScreenHeight;
    final size = Size(
      AppSizes.minTouch,
      short ? AppSizes.buttonHeightSheet : AppSizes.pillButtonHeight,
    );
    const padding = EdgeInsets.all(AppSizes.s8);
    return Row(
      spacing: AppSizes.s8,
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onSecondary,
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.chip,
              foregroundColor: AppColors.ink,
              side: BorderSide.none,
              minimumSize: size,
              padding: padding,
            ),
            child: Text(secondaryLabel, textAlign: TextAlign.center),
          ),
        ),
        Expanded(
          flex: 2,
          child: FilledButton(
            onPressed: onPrimary,
            style: FilledButton.styleFrom(
              backgroundColor: danger ? AppColors.danger : null,
              minimumSize: size,
              padding: padding,
              textStyle: AppText.subtitle,
            ),
            child: _label(),
          ),
        ),
      ],
    );
  }

  Widget _label() {
    final text = Text(primaryLabel, textAlign: TextAlign.center);
    if (!busy) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSizes.s8,
      children: [
        const SizedBox.square(
          dimension: AppSizes.s20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        Flexible(child: text),
      ],
    );
  }
}
