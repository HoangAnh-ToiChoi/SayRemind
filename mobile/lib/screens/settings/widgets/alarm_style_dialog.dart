import 'package:flutter/material.dart';

import '../../../core/alarm/alarm_prefs.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../helpers/alarm_prefs_labels.dart';

/// Hộp giữa màn hình chọn kiểu báo; chọn là đóng và trả kiểu được chọn.
class AlarmStyleDialog extends StatelessWidget {
  const AlarmStyleDialog({super.key, required this.selected});

  final AlarmStyle selected;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(AppSizes.s24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.modalMaxWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSizes.s8,
            children: [
              Text('Kiểu báo', style: Theme.of(context).textTheme.titleLarge),
              for (final style in AlarmStyle.values)
                ListTile(
                  selected: style == selected,
                  selectedTileColor: AppColors.brandSoft,
                  selectedColor: AppColors.brandStrong,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.rButton),
                  ),
                  onTap: () => Navigator.pop(context, style),
                  leading: Icon(
                    style == selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                  ),
                  title: Text(styleLabel(style)),
                ),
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
