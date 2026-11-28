import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../helpers/diff_rows.dart';
import 'update_time.dart';

/// Lịch trước và sau khi sửa: giá trị cũ gạch ngang, giá trị mới cỡ lớn. Ngày
/// giờ luôn hiện, mọi mục đổi đều nêu rõ.
class UpdateSummary extends StatelessWidget {
  const UpdateSummary({super.key, required this.rows});

  final List<DiffRow> rows;

  DiffRow _row(String label) => rows.firstWhere((row) => row.label == label);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final title = _row(titleRow);
    final repeat = _row(repeatRow);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.s12,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSizes.s4,
          children: [
            if (title.changed)
              ChangedValue(title)
            else
              Text(title.after, style: text.titleMedium),
            if (repeat.changed)
              ChangedValue(repeat)
            else
              Text(
                '${repeat.after} · không đổi',
                style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
              ),
          ],
        ),
        UpdateTime(date: _row(dateRow), time: _row(timeRow)),
        for (final row in rows)
          if (row.label == noteRow) ChangedValue(row),
      ],
    );
  }
}

/// Một mục chữ bị đổi.
class ChangedValue extends StatelessWidget {
  const ChangedValue(this.row, {super.key});

  final DiffRow row;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: AppColors.brandSoft,
        borderRadius: BorderRadius.circular(AppSizes.rField),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSizes.s4,
        children: [
          Text(
            '${row.label} · đổi thành',
            style: text.labelMedium?.copyWith(color: AppColors.brandStrong),
          ),
          Text(
            row.before,
            // Trình đọc màn hình không đọc được nét gạch ngang
            semanticsLabel: 'Đang là ${row.before}',
            style: text.bodyMedium?.copyWith(
              color: AppColors.inkMuted,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          Text(
            row.after,
            style: text.titleLarge?.copyWith(color: AppColors.brandStrong),
          ),
        ],
      ),
    );
  }
}
