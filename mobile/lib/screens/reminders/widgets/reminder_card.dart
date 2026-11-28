import 'package:flutter/material.dart';

import '../../../core/format/date_labels.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../helpers/group_reminders.dart';

class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.entry,
    required this.today,
    required this.onTap,
    required this.onDone,
  });

  final ReminderEntry entry;

  /// Giờ treo tường hiện tại.
  final DateTime today;
  final VoidCallback onTap;

  /// Chỉ hiện nút "Xong" cho lịch đã lỡ.
  final VoidCallback onDone;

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
    final repeat = repeatLabel(entry.reminder.repeat);
    final done = entry.missed
        ? OutlinedButton(onPressed: onDone, child: const Text('Xong'))
        : null;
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
              Text(timeLabel(entry.wall), style: text.titleMedium),
              Text(cardDayLabel(entry.wall, today), style: muted),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSizes.s4,
            children: [
              Text(
                entry.reminder.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall,
              ),
              Text(
                entry.missed ? 'Đã lỡ · $repeat' : repeat,
                style: entry.missed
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
