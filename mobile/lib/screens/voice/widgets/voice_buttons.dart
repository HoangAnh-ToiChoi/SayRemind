import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

/// Hàng nút đáy: nút phụ 1 phần, nút chính 2 phần.
class VoiceButtons extends StatelessWidget {
  const VoiceButtons({
    super.key,
    required this.secondaryLabel,
    required this.onSecondary,
    required this.primaryLabel,
    required this.onPrimary,
    this.busy = false,
  });

  final String secondaryLabel;
  final VoidCallback? onSecondary;
  final String primaryLabel;

  /// null thì nút bị khóa.
  final VoidCallback? onPrimary;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final short =
        MediaQuery.sizeOf(context).height < AppSizes.shortScreenHeight;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.screenPadding,
          vertical: short ? AppSizes.s8 : AppSizes.s16,
        ),
        child: Row(
          spacing: AppSizes.s12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onSecondary,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.ink,
                  backgroundColor: AppColors.surface,
                  padding: const EdgeInsets.all(AppSizes.s8),
                ),
                child: Text(secondaryLabel, textAlign: TextAlign.center),
              ),
            ),
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: onPrimary,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(AppSizes.s8),
                ),
                child: _label(),
              ),
            ),
          ],
        ),
      ),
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
