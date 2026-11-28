import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../format/date_labels.dart';
import '../recurrence/next_occurrence.dart';
import 'sheet_actions.dart';
import 'slide_in.dart';
import 'speech_bubble.dart';
import 'status_banner.dart';
import '../../theme/app_icons.dart';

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
      insetPadding: const EdgeInsets.all(AppSizes.s16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.modalMaxWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.s20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSizes.s12,
            children: [
              if (said != null) SpeechBubble(said),
              Row(
                spacing: AppSizes.s12,
                children: [
                  const CircleAvatar(
                    radius: AppSizes.s24,
                    backgroundColor: AppColors.dangerSoft,
                    child: Icon(AppIcons.delete, color: AppColors.danger),
                  ),
                  Expanded(
                    child: Text('Xóa lịch này?', style: text.titleLarge),
                  ),
                ],
              ),
              _Target(title: title, when: when, repeat: repeat),
              // "Xóa lịch ngày mai" của lịch lặp là mất cả chuỗi, phải nói
              // trước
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
              SheetActions(
                secondaryLabel: 'Giữ lại',
                onSecondary: busy ? null : onKeep,
                primaryLabel: busy ? 'Đang xóa…' : 'Xóa',
                onPrimary: busy ? null : onDelete,
                danger: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Target extends StatelessWidget {
  const _Target({
    required this.title,
    required this.when,
    required this.repeat,
  });

  final String title;
  final String when;
  final Repeat repeat;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSizes.rField),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSizes.s4,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: title, style: text.titleMedium),
                TextSpan(text: ' · $when'),
              ],
            ),
            style: text.bodyMedium,
          ),
          Text('Lặp lại: ${repeatLabel(repeat)}', style: text.bodyMedium),
        ],
      ),
    );
  }
}
