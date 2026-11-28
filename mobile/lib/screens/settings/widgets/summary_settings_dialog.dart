import 'package:flutter/material.dart';

import '../../../core/widgets/slide_in.dart';
import '../../../theme/app_sizes.dart';
import 'summary_settings_section.dart';

/// Hộp giữa màn hình để bật tắt và chọn giờ tóm tắt buổi sáng.
Future<void> showSummarySettings(BuildContext context) => showDialog<void>(
  context: context,
  builder: (_) => const SlideIn(child: _SummarySettingsDialog()),
);

class _SummarySettingsDialog extends StatelessWidget {
  const _SummarySettingsDialog();

  @override
  Widget build(BuildContext context) {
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
              Text(
                'Tóm tắt buổi sáng',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SummarySettingsSection(),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Đóng'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
