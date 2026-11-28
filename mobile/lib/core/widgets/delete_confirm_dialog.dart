import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../format/date_labels.dart';
import '../recurrence/next_occurrence.dart';
import 'status_banner.dart';
import '../../theme/app_icons.dart';
import 'slide_in.dart';

/// Hỏi lại trước khi xóa một lịch. Trả true khi người dùng bấm Xóa.
Future<bool> confirmDeleteReminder(
  BuildContext context, {
  required String title,
  required String when,
  required Repeat repeat,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => SlideIn(
      child: DeleteReminderDialog(
        title: title,
        when: when,
        repeat: repeat,
        onKeep: () => Navigator.pop(context, false),
        onDelete: () => Navigator.pop(context, true),
      ),
    ),
  );
  return confirmed ?? false;
}

/// Hộp hỏi xóa. Dùng trong hộp thoại hoặc đặt thẳng lên một màn.
class DeleteReminderDialog extends StatelessWidget {
  const DeleteReminderDialog({
    super.key,
    required this.title,
    required this.when,
    required this.repeat,
    required this.onKeep,
    required this.onDelete,
    this.heard,
    this.busy = false,
    this.error,
  });

  final String title;
  final String when;
  final Repeat repeat;
  final VoidCallback onKeep;
  final VoidCallback onDelete;

  /// Câu người dùng đã nói, khi hộp mở từ thẻ giọng nói.
  final String? heard;

  /// Đang xóa: khóa hai nút.
  final bool busy;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final message = error;
    final said = heard;
    final muted = text.bodySmall?.copyWith(color: AppColors.inkMuted);
    return Dialog(
      insetPadding: const EdgeInsets.all(AppSizes.s24),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSizes.s16,
          children: [
            if (said != null) Text('Bạn nói: "$said"', style: muted),
            const CircleAvatar(
              radius: AppSizes.s24,
              backgroundColor: AppColors.dangerSoft,
              child: Icon(AppIcons.delete, color: AppColors.danger),
            ),
            Text('Xóa lịch này?', style: text.titleLarge),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: title, style: text.titleSmall),
                  TextSpan(text: ' · $when'),
                ],
              ),
              style: text.bodyMedium,
            ),
            Text('Lặp lại: ${repeatLabel(repeat)}', style: text.bodyMedium),
            // "Xóa lịch ngày mai" của lịch lặp là mất cả chuỗi, phải nói trước
            if (repeat != Repeat.none)
              Text(
                'Xóa sẽ bỏ cả mọi lần nhắc sau này, không chỉ lần này.',
                style: text.bodyMedium?.copyWith(color: AppColors.dangerInk),
              ),
            Text(
              'Báo thức của lịch này cũng bị hủy. Không hoàn tác được.',
              style: muted,
            ),
            if (message != null) StatusBanner(message: message),
            Row(
              spacing: AppSizes.s12,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: busy ? null : onKeep,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.ink,
                    ),
                    child: const Text('Giữ lại', textAlign: TextAlign.center),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: busy ? null : onDelete,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.danger,
                    ),
                    child: Text(
                      busy ? 'Đang xóa…' : 'Xóa',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
