import 'package:flutter/material.dart';

import '../../../core/format/date_labels.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../helpers/group_reminders.dart';

/// Chấm trên trục: việc hôm nay, việc ngày sau, việc đã lỡ.
enum TimelineKind { today, later, missed }

/// Một việc trên trục thời gian: giờ bên trái, vạch nối, thẻ bên phải.
class TimelineTile extends StatelessWidget {
  const TimelineTile({
    super.key,
    required this.entry,
    required this.today,
    required this.kind,
    required this.last,
    required this.child,
  });

  final ReminderEntry entry;

  /// Giờ treo tường hiện tại.
  final DateTime today;
  final TimelineKind kind;

  /// Việc cuối nhóm: vạch dừng ở chấm.
  final bool last;

  /// Thẻ bên phải, thường là [TimelineCard] bọc thao tác vuốt.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final width = MediaQuery.textScalerOf(context)
        .scale(AppSizes.timelineTimeWidth);
    const dotTop = AppSizes.timelineStem;
    return Stack(
      children: [
        Positioned(
          left: width + AppSizes.s8 + AppSizes.timelineRail / 2 - 1,
          top: 0,
          bottom: last ? null : 0,
          height: last ? dotTop : null,
          width: 2,
          child: const ColoredBox(color: AppColors.timelineLine),
        ),
        Positioned(
          left: width + AppSizes.s8,
          top: dotTop,
          width: AppSizes.timelineRail,
          child: Center(child: _Dot(kind)),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: width,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSizes.s12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fit(Text(timeLabel(entry.wall), style: text.titleSmall)),
                    if (kind != TimelineKind.today)
                      _fit(
                        Text(
                          cardDayLabel(entry.wall, today),
                          style: text.labelMedium?.copyWith(
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSizes.timelineRail + AppSizes.s16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.s8),
                child: child,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _fit(Widget child) => FittedBox(fit: BoxFit.scaleDown, child: child);
}

class _Dot extends StatelessWidget {
  const _Dot(this.kind);

  final TimelineKind kind;

  @override
  Widget build(BuildContext context) {
    final size = kind == TimelineKind.later
        ? AppSizes.timelineDotSmall
        : AppSizes.timelineDot;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: switch (kind) {
            TimelineKind.today => AppColors.brand,
            TimelineKind.later => AppColors.timelineDot,
            TimelineKind.missed => AppColors.warning,
          },
          width: 2,
        ),
      ),
    );
  }
}

/// Tên và dòng phụ; lịch đã lỡ có thêm nút "Xong".
class TimelineCard extends StatelessWidget {
  const TimelineCard({
    super.key,
    required this.title,
    required this.caption,
    required this.onTap,
    this.warning = false,
    this.onDone,
  });

  final String title;
  final String caption;

  /// Dòng phụ đang báo điều cần chú ý (lịch đã lỡ).
  final bool warning;
  final VoidCallback onTap;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final done = onDone;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSizes.rCard),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.s16,
            vertical: AppSizes.s12,
          ),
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
              Text(
                caption,
                style: text.bodySmall?.copyWith(
                  color: warning ? AppColors.warning : AppColors.inkMuted,
                ),
              ),
              if (done != null)
                OutlinedButton(onPressed: done, child: const Text('Xong')),
            ],
          ),
        ),
      ),
    );
  }
}
