import 'package:flutter/material.dart';

import '../../../core/format/date_labels.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../helpers/countdown_label.dart';
import '../helpers/group_reminders.dart';
import '../../../theme/app_icons.dart';

class NextUpBanner extends StatelessWidget {
  const NextUpBanner({
    super.key,
    required this.entry,
    required this.now,
    required this.today,
  });

  final ReminderEntry entry;
  final DateTime now;

  /// Giờ treo tường hiện tại.
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final day = cardDayLabel(entry.wall, today);
    final time = timeLabel(entry.wall);
    final when = day == 'Hôm nay' ? time : '$day, $time';
    return Container(
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: AppColors.brandSoft,
        borderRadius: BorderRadius.circular(AppSizes.rCard),
      ),
      child: Row(
        spacing: AppSizes.s12,
        children: [
          const Icon(AppIcons.time, color: AppColors.brand),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSizes.s4,
              children: [
                Text(
                  'Việc kế tiếp · ${countdownLabel(entry.at.difference(now))}',
                  style: text.labelMedium?.copyWith(
                    color: AppColors.brandStrong,
                  ),
                ),
                Text(
                  '${entry.reminder.title} · $when',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
