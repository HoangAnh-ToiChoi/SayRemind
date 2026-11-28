import 'package:flutter/material.dart';

import '../../../core/widgets/sheet_actions.dart';
import '../../../theme/app_sizes.dart';

/// Hàng nút đáy của màn nói và thẻ xác nhận.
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
        child: SheetActions(
          secondaryLabel: secondaryLabel,
          onSecondary: onSecondary,
          primaryLabel: primaryLabel,
          onPrimary: onPrimary,
          busy: busy,
        ),
      ),
    );
  }
}
