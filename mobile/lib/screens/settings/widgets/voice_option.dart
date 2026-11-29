import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_icons.dart';
import '../../../theme/app_sizes.dart';

/// Một lựa chọn giọng trong hộp "Giọng đọc".
class VoiceOption extends StatelessWidget {
  const VoiceOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    selected: selected,
    selectedTileColor: AppColors.brandSoft,
    selectedColor: AppColors.brandStrong,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.rButton),
    ),
    onTap: onTap,
    leading: Icon(selected ? AppIcons.radioOn : AppIcons.radioOff),
    title: Text(label),
  );
}
