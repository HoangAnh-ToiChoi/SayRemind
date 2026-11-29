import 'package:flutter/material.dart';

import '../../../core/format/date_labels.dart';
import '../../../core/widgets/date_time_fields.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';

/// Một lịch trong thẻ nhiều lịch: chạm dòng để bỏ hoặc chọn lại, chạm giờ để
/// đổi giờ.
class SlotRow extends StatelessWidget {
  const SlotRow({
    super.key,
    required this.wall,
    required this.selected,
    required this.onToggle,
    required this.onTime,
  });

  /// Lần nhắc đầu tiên, theo giờ treo tường.
  final DateTime wall;
  final bool selected;

  /// null thì cả dòng bị khóa (đang lưu).
  final VoidCallback? onToggle;
  final void Function(int hour, int minute) onTime;

  Future<void> _pick(BuildContext context) async {
    final time = await pickTime24(context, wall.hour, wall.minute);
    if (time != null && context.mounted) onTime(time.hour, time.minute);
  }

  @override
  Widget build(BuildContext context) {
    final toggle = onToggle;
    final strong = selected ? AppColors.brandStrong : AppColors.inkMuted;
    return Material(
      color: selected ? AppColors.brandSoft : AppColors.chip,
      borderRadius: BorderRadius.circular(AppSizes.rPanel),
      clipBehavior: Clip.antiAlias,
      child: CheckboxListTile(
        value: selected,
        onChanged: toggle == null ? null : (_) => toggle(),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSizes.s8),
        title: Text(
          weekdayLabel(wall),
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(color: strong),
        ),
        subtitle: Text('Lần đầu ${dayMonthLabel(wall)}'),
        secondary: TextButton(
          onPressed: toggle == null ? null : () => _pick(context),
          child: Text(
            timeLabel(wall),
            style: AppText.screenTitle.copyWith(
              color: selected ? AppColors.brand : AppColors.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}
