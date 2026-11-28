import 'package:flutter/material.dart';

import 'reminder_card.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../providers/summary_provider.dart';
import '../../../theme/app_icons.dart';

const _fromDevice = 'Chưa tóm tắt được bằng AI, đang đọc lịch lưu trên máy.';

/// Câu tóm tắt, nút đọc lại và các việc trong ngày.
class SummaryContent extends StatelessWidget {
  const SummaryContent({
    super.key,
    required this.summary,
    required this.today,
    required this.onReplay,
    required this.onRetry,
  });

  final SummaryState summary;

  /// Giờ treo tường hiện tại.
  final DateTime today;
  final VoidCallback onReplay;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final error = summary.aiError;
    final empty = summary.lines.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.s12,
      children: [
        if (error != null)
          StatusBanner(
            title: _fromDevice,
            message: error.message,
            kind: StatusKind.warning,
            onAction: onRetry,
          ),
        if (empty)
          const Icon(
            AppIcons.allDone,
            size: AppSizes.emptyMarkIcon,
            color: AppColors.brand,
          ),
        Container(
          padding: const EdgeInsets.all(AppSizes.s20),
          decoration: BoxDecoration(
            color: AppColors.brandSoft,
            borderRadius: BorderRadius.circular(AppSizes.rPanel),
          ),
          child: Text(
            summary.text,
            textAlign: empty ? TextAlign.center : TextAlign.start,
            style: text.titleMedium,
          ),
        ),
        Align(
          alignment: empty ? Alignment.center : Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: onReplay,
            icon: const Icon(AppIcons.readAloud),
            label: const Text('Đọc lại'),
          ),
        ),
        for (final line in summary.lines)
          ReminderCard(
            wall: line.wall,
            today: today,
            title: line.title,
            caption: line.caption,
          ),
      ],
    );
  }
}
