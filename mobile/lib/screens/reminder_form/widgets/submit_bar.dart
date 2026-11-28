import 'package:flutter/material.dart';

import '../../../core/widgets/status_banner.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';
import '../../../core/reminders/form/reminder_form_state.dart';

/// Đáy form: banner lỗi gửi (nếu có) và nút lưu.
class SubmitBar extends StatelessWidget {
  const SubmitBar({
    super.key,
    required this.busy,
    required this.error,
    required this.onSave,
    required this.onRetry,
  });

  final FormAction? busy;
  final String? error;
  final VoidCallback onSave;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final message = error;
    final label = switch (busy) {
      FormAction.save => 'Đang lưu…',
      FormAction.delete => 'Đang xóa…',
      null => 'Lưu lịch',
    };
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.headerLine)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSizes.s12,
            children: [
              if (message != null)
                StatusBanner(message: message, onAction: onRetry),
              FilledButton(
                onPressed: busy == null ? onSave : null,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(
                    AppSizes.buttonHeightBottom,
                  ),
                  textStyle: AppText.subtitle,
                ),
                child: busy == null
                    ? Text(label)
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: AppSizes.s12,
                        children: [
                          const SizedBox.square(
                            dimension: AppSizes.s20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          Text(label),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
