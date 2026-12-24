import 'package:flutter/material.dart';

import '../../../core/alarm/scheduled_alarm.dart';
import '../../../core/format/date_labels.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';
import '../helpers/spoken_text.dart';
import 'alarm_clock.dart';

/// Ngày, giờ, tiêu đề, ghi chú. Giờ và tiêu đề luôn thấy ngay: màn thấp thì thu
/// nhỏ giờ, bỏ vòng chuông; chỉ ghi chú và câu đang đọc phải cuộn.
class AlarmDetails extends StatelessWidget {
  const AlarmDetails({
    super.key,
    required this.alarm,
    required this.wall,
    required this.readsAloud,
  });

  final ScheduledAlarm alarm;

  /// Giờ treo tường hiện tại, chạy theo đồng hồ.
  final DateTime wall;

  /// false ở kiểu "Chỉ rung": máy không đọc nên không ghi "Đang đọc".
  final bool readsAloud;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        // Chữ càng to thì càng cần cao mới đủ chỗ cho bản đầy đủ
        final roomy =
            box.maxHeight >= scaler.scale(AppSizes.alarmRoomyHeight) &&
            box.maxWidth >= AppSizes.alarmRing;
        final muted = AppText.body.copyWith(color: AppColors.alarmInkMuted);
        final time = timeLabel(wall);
        return Column(
          children: [
            Text(headerDateLabel(wall), style: muted),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (roomy) AlarmRing(time) else CompactAlarmTime(time),
                  SizedBox(height: roomy ? AppSizes.s24 : AppSizes.s8),
                  Semantics(
                    header: true,
                    child: Text(
                      alarm.title,
                      textAlign: TextAlign.center,
                      maxLines: roomy ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.hero.copyWith(color: AppColors.ink),
                    ),
                  ),
                  Flexible(
                    child: _Extras(
                      alarm: alarm,
                      style: muted,
                      readsAloud: readsAloud,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Extras extends StatelessWidget {
  const _Extras({
    required this.alarm,
    required this.style,
    required this.readsAloud,
  });

  final ScheduledAlarm alarm;
  final TextStyle style;
  final bool readsAloud;

  @override
  Widget build(BuildContext context) {
    final note = alarm.note;
    return SingleChildScrollView(
      child: Column(
        children: [
          if (note != null) ...[
            const SizedBox(height: AppSizes.s12),
            Text(note, textAlign: TextAlign.center, style: style),
          ],
          if (readsAloud) ...[
            const SizedBox(height: AppSizes.s16),
            Text(
              'Đang đọc: “${spokenText(alarm.title)}”',
              textAlign: TextAlign.center,
              style: style,
            ),
          ],
        ],
      ),
    );
  }
}
