import 'package:flutter/material.dart';

import '../../../core/widgets/sheet_actions.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../theme/app_sizes.dart';

/// Khung hộp xác nhận của mục Tài khoản: nội dung cuộn được, hai nút.
class ConfirmDialogFrame extends StatelessWidget {
  const ConfirmDialogFrame({
    super.key,
    required this.title,
    required this.children,
    required this.keepLabel,
    required this.confirmLabel,
    required this.onKeep,
    required this.onConfirm,
    this.error,
  });

  final String title;
  final List<Widget> children;
  final String keepLabel;
  final String confirmLabel;

  /// null thì nút bị khóa.
  final VoidCallback? onKeep;
  final VoidCallback? onConfirm;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final message = error;
    return Dialog(
      insetPadding: const EdgeInsets.all(AppSizes.s16),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSizes.s16,
          children: [
            Text(title, style: text.titleLarge),
            ...children,
            if (message != null) StatusBanner(message: message),
            SheetActions(
              secondaryLabel: keepLabel,
              onSecondary: onKeep,
              primaryLabel: confirmLabel,
              onPrimary: onConfirm,
              danger: true,
            ),
          ],
        ),
      ),
    );
  }
}
