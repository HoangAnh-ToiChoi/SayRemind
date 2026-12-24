import 'package:flutter/material.dart';

import '../../../core/alarm/scheduled_alarm.dart';
import '../../../theme/app_sizes.dart';
import 'alarm_buttons.dart';
import 'alarm_details.dart';

class AlarmView extends StatelessWidget {
  const AlarmView({
    super.key,
    required this.alarm,
    required this.wall,
    required this.readsAloud,
    required this.onDone,
    required this.onSnooze,
  });

  final ScheduledAlarm alarm;

  /// Giờ treo tường hiện tại, chạy theo đồng hồ.
  final DateTime wall;
  final bool readsAloud;
  final VoidCallback onDone;
  final VoidCallback onSnooze;

  @override
  Widget build(BuildContext context) {
    final details = Expanded(
      child: AlarmDetails(alarm: alarm, wall: wall, readsAloud: readsAloud),
    );
    final buttons = AlarmButtons(onDone: onDone, onSnooze: onSnooze);
    return Padding(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth > box.maxHeight
            // Nằm ngang: nút sang bên phải để chữ có đủ chiều cao
            ? Row(
                spacing: AppSizes.s24,
                children: [
                  details,
                  SizedBox(
                    width: AppSizes.alarmSideActionsWidth,
                    child: buttons,
                  ),
                ],
              )
            : Column(spacing: AppSizes.s16, children: [details, buttons]),
      ),
    );
  }
}
