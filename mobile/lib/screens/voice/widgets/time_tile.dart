import 'package:flutter/material.dart';

import '../../../core/format/date_labels.dart';
import '../../../core/widgets/date_time_fields.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';
import '../helpers/day_line.dart';

/// Ô giờ lớn của thẻ tạo: chạm là chọn ngày rồi chọn giờ.
class TimeTile extends StatelessWidget {
  const TimeTile({
    super.key,
    required this.wall,
    required this.today,
    required this.onDate,
    required this.onTime,
    this.error,
  });

  final DateTime wall;
  final DateTime today;
  final ValueChanged<DateTime> onDate;
  final void Function(int hour, int minute) onTime;
  final String? error;

  Future<void> _pick(BuildContext context) async {
    final date = await pickDate(context, wall, today);
    if (date == null || !context.mounted) return;
    onDate(date);
    final time = await pickTime24(context, wall.hour, wall.minute);
    if (time != null && context.mounted) onTime(time.hour, time.minute);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final strong = text.titleSmall?.copyWith(color: AppColors.brandStrong);
    final shape = BorderRadius.circular(AppSizes.rPanel);
    final message = error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.s8,
      children: [
        Semantics(
          button: true,
          child: Material(
            color: AppColors.brandSoft,
            shape: RoundedRectangleBorder(
              borderRadius: shape,
              side: message == null
                  ? BorderSide.none
                  : const BorderSide(color: AppColors.danger),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _pick(context),
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.s16),
                child: Column(
                  spacing: AppSizes.s4,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        timeLabel(wall),
                        style: AppText.cardTime.copyWith(
                          color: AppColors.brand,
                        ),
                      ),
                    ),
                    Text(
                      dayLine(wall, today),
                      textAlign: TextAlign.center,
                      style: strong,
                    ),
                    Text(
                      'Chạm để đổi ngày giờ',
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(
                        color: AppColors.brandStrong,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (message != null)
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: AppColors.danger),
            ),
          ),
      ],
    );
  }
}
