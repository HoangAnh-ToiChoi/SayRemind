import 'package:flutter/material.dart';

import '../../../core/alarm/scheduled_alarm.dart';
import '../../../core/format/date_labels.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';
import '../helpers/spoken_text.dart';
import '../../../theme/app_icons.dart';

/// Giờ, tiêu đề, ghi chú. Giờ và tiêu đề luôn thấy ngay: màn thấp thì thu nhỏ
/// giờ, bỏ chuông; chỉ ghi chú và câu đang đọc phải cuộn.
class AlarmDetails extends StatelessWidget {
  const AlarmDetails({
    super.key,
    required this.alarm,
    required this.wall,
    required this.readsAloud,
  });

  final ScheduledAlarm alarm;

  /// Giờ treo tường của lúc kêu.
  final DateTime wall;

  /// false ở kiểu "Chỉ rung": máy không đọc nên không ghi "Đang đọc".
  final bool readsAloud;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        // Chữ càng to thì càng cần cao mới đủ chỗ cho bản đầy đủ
        final roomy = box.maxHeight >= scaler.scale(AppSizes.alarmRoomyHeight);
        final muted = AppText.body.copyWith(color: AppColors.alarmInkMuted);
        final time = roomy ? AppText.alarmTime : AppText.alarmTimeCompact;
        final gap = SizedBox(height: roomy ? AppSizes.s32 : AppSizes.s8);
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(headerDateLabel(wall), style: muted),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                timeLabel(wall),
                style: time.copyWith(color: AppColors.ink),
              ),
            ),
            gap,
            if (roomy) ...[const _Bell(), gap],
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
        AppIcons.ringing,
        size: AppSizes.emptyMarkIcon,
        color: AppColors.brand,
      ),
    );
  }
}
