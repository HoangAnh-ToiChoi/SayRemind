import 'package:flutter/material.dart';

import '../../../core/alarm/scheduled_alarm.dart';
import '../../../core/format/date_labels.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';
import '../helpers/spoken_text.dart';
import 'alarm_buttons.dart';

class AlarmView extends StatelessWidget {
  const AlarmView({
    super.key,
    required this.alarm,
    required this.wall,
    required this.onDone,
    required this.onSnooze,
  });

  final ScheduledAlarm alarm;

  /// Giờ treo tường của lúc kêu.
  final DateTime wall;
  final VoidCallback onDone;
  final VoidCallback onSnooze;

  @override
  Widget build(BuildContext context) {
    final muted = AppText.body.copyWith(color: AppColors.alarmInkMuted);
    final note = alarm.note;
    return Padding(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: Column(
        children: [
          // Tiêu đề dài hoặc cỡ chữ to thì cuộn, hai nút luôn ở dưới
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Text(headerDateLabel(wall), style: muted),
                    FittedBox(
                      child: Text(
                        timeLabel(wall),
                        style: AppText.alarmTime.copyWith(
                          color: AppColors.surface,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.s32),
                    const _Bell(),
                    const SizedBox(height: AppSizes.s32),
                    Semantics(
                      header: true,
                      child: Text(
                        alarm.title,
                        textAlign: TextAlign.center,
                        style: AppText.hero.copyWith(color: AppColors.surface),
                      ),
                    ),
                    if (note != null) ...[
                      const SizedBox(height: AppSizes.s12),
                      Text(note, textAlign: TextAlign.center, style: muted),
                    ],
                    const SizedBox(height: AppSizes.s24),
                    Text(
                      'Đang đọc: “${spokenText(alarm.title)}”',
                      textAlign: TextAlign.center,
                      style: muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.s16),
          AlarmButtons(onDone: onDone, onSnooze: onSnooze),
        ],
      ),
    );
  }
}

class _Bell extends StatelessWidget {
  const _Bell();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.emptyMarkRadius * 2,
      height: AppSizes.emptyMarkRadius * 2,
      decoration: const BoxDecoration(
        color: AppColors.alarmSurface,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.notifications_active_outlined,
        size: AppSizes.emptyMarkIcon,
        color: AppColors.surface,
      ),
    );
  }
}
