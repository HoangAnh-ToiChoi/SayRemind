import 'package:flutter/material.dart';

import '../../../core/format/date_labels.dart';
import '../../../core/recurrence/next_occurrence.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';
import '../../../theme/app_theme.dart';
import '../helpers/countdown_label.dart';
import '../helpers/group_reminders.dart';

/// Ô lớn của việc kế tiếp; giờ là thứ nổi nhất.
class NextUpCard extends StatelessWidget {
  const NextUpCard({
    super.key,
    required this.entry,
    required this.now,
    required this.today,
    required this.compact,
    required this.onTap,
    required this.onDone,
  });

  final ReminderEntry entry;
  final DateTime now;

  /// Giờ treo tường hiện tại.
  final DateTime today;

  /// Màn chật (thấp, hoặc đang có thẻ cảnh báo): giờ nhỏ lại.
  final bool compact;
  final VoidCallback onTap;
  final Future<void> Function() onDone;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.inkMuted);
    final repeat = entry.reminder.repeat;
    final shape = BorderRadius.circular(AppSizes.rPanel);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: AppTheme.softShadow,
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.s20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSizes.s8,
              children: [
                _Heading(countdownLabel(entry.at.difference(now))),
                // Một dòng: chữ to hay màn hẹp thì thu lại chứ không gãy
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    timeLabel(entry.wall),
                    style:
                        (compact ? AppText.nextTimeCompact : AppText.nextTime)
                            .copyWith(color: AppColors.brand),
                  ),
                ),
                Text(
                  entry.reminder.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleLarge,
                ),
                Text(
                  '${cardDayLabel(entry.wall, today)} · ${repeatLabel(repeat)}',
                  style: muted,
                ),
                // Server không có "xong một lần" cho lịch lặp, và xếp hàng chờ
                // lúc mất mạng sẽ hủy báo thức cả chuỗi
                if (repeat == Repeat.none) _DoneButton(onDone: onDone),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.countdown);

  final String countdown;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSizes.s8,
      runSpacing: AppSizes.s4,
      children: [
        Text(
          'VIỆC KẾ TIẾP',
          style: text.labelMedium?.copyWith(color: AppColors.inkMuted),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.s12,
            vertical: AppSizes.s4,
          ),
          decoration: BoxDecoration(
            color: AppColors.brandSoft,
            borderRadius: BorderRadius.circular(AppSizes.rPill),
          ),
          child: Text(
            countdown,
            style: text.labelMedium?.copyWith(color: AppColors.brandStrong),
          ),
        ),
      ],
    );
  }
}

/// Khóa nút trong lúc gửi để bấm đúp không gửi hai lần.
class _DoneButton extends StatefulWidget {
  const _DoneButton({required this.onDone});

  final Future<void> Function() onDone;

  @override
  State<_DoneButton> createState() => _DoneButtonState();
}

class _DoneButtonState extends State<_DoneButton> {
  var _busy = false;

  Future<void> _run() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onDone();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: _busy ? null : _run,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.brandSoft,
        foregroundColor: AppColors.brandStrong,
        minimumSize: const Size.fromHeight(AppSizes.minTouch),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.rButton),
        ),
      ),
      child: const Text('Đánh dấu đã xong', textAlign: TextAlign.center),
    );
  }
}
