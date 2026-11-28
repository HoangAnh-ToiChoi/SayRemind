import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_icons.dart';

enum StatusKind { warning, danger }

/// Banner báo tình trạng: biểu tượng, chữ và nút tùy chọn.
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.message,
    this.title,
    this.kind = StatusKind.danger,
    this.icon = AppIcons.error,
    this.actionLabel = 'Thử lại',
    this.onAction,
  });

  final String? title;
  final String message;
  final StatusKind kind;
  final IconData icon;
  final String actionLabel;

  /// null thì không có nút.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final (background, accent, ink) = switch (kind) {
      StatusKind.warning => (
        AppColors.warningSoft,
        AppColors.warning,
        AppColors.warningInk,
      ),
      StatusKind.danger => (
        AppColors.dangerSoft,
        AppColors.danger,
        AppColors.dangerInk,
      ),
    };
    final text = Theme.of(context).textTheme;
    final heading = title;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSizes.s16),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppSizes.rCard),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSizes.s8,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSizes.s12,
              children: [
                Icon(icon, size: AppSizes.s20, color: accent),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSizes.s4,
                    children: [
                      if (heading != null)
                        Text(
                          heading,
                          style: text.titleSmall?.copyWith(color: ink),
                        ),
                      Text(
                        message,
                        style: text.bodySmall?.copyWith(color: ink),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (onAction != null)
              OutlinedButton(
                onPressed: onAction,
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: accent,
                  side: BorderSide(color: accent),
                  shape: const StadiumBorder(),
                  minimumSize: const Size.square(AppSizes.minTouch),
                ),
                child: Text(actionLabel),
              ),
          ],
        ),
      ),
    );
  }
}
