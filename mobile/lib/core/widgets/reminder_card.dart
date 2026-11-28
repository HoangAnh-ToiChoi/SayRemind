import 'package:flutter/material.dart';

import '../format/date_labels.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

/// Giờ và ngày bên trái, tên và dòng phụ bên phải.
class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.wall,
    required this.today,
    required this.title,
    this.caption,
    this.warning = false,
    this.onTap,
    this.onDone,
  });

  /// Giờ treo tường của lịch và của hiện tại.
  final DateTime wall;
  final DateTime today;
  final String title;
  final String? caption;

  /// Dòng phụ đang báo điều cần chú ý (lịch đã lỡ).
  final bool warning;
  final VoidCallback? onTap;

  /// Có thì hiện nút "Xong".
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.s16),
          child: LayoutBuilder(
            builder: (context, box) => _row(
              context,
              narrow:
                  box.maxWidth <
                  MediaQuery.textScalerOf(context)
                      .scale(AppSizes.reminderCardSideActionWidth),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, {required bool narrow}) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.inkMuted);
    final done = onDone == null
        ? null
        : OutlinedButton(onPressed: onDone, child: const Text('Xong'));
    final detail = caption;
    return Row(
      spacing: AppSizes.s12,
      children: [
        ConstrainedBox(
          // Cột giờ nở theo cỡ chữ hệ thống để ngày không bị gãy dòng
          constraints: BoxConstraints(
            minWidth: MediaQuery.textScalerOf(context)
                .scale(AppSizes.reminderTimeWidth),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(timeLabel(wall), style: text.titleMedium),
              Text(cardDayLabel(wall, today), style: muted),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSizes.s4,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall,
              ),
              if (detail != null)
                Text(
                  detail,
                  style: warning
                      ? text.bodySmall?.copyWith(color: AppColors.warning)
                      : muted,
                ),
              if (narrow) ?done,
            ],
          ),
        ),
        if (!narrow) ?done,
      ],
    );
  }
}
