import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

/// Hỏi lại trước khi xóa một lịch. Trả true khi người dùng bấm Xóa.
Future<bool> confirmDeleteReminder(
  BuildContext context, {
  required String title,
  required String when,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => _DeleteDialog(title: title, when: when),
  );
  return confirmed ?? false;
}

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({required this.title, required this.when});

  final String title;
  final String when;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Dialog(
      insetPadding: const EdgeInsets.all(AppSizes.s24),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSizes.s16,
          children: [
            const CircleAvatar(
              radius: AppSizes.s24,
              backgroundColor: AppColors.dangerSoft,
              child: Icon(
                Icons.delete_outline_rounded,
                color: AppColors.danger,
              ),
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
            Text(
              'Báo thức của lịch này cũng bị hủy. Không hoàn tác được.',
              style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
            ),
            Row(
              spacing: AppSizes.s12,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.ink,
                    ),
                    child: const Text('Giữ lại', textAlign: TextAlign.center),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.danger,
                    ),
                    child: const Text('Xóa'),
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
