import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/color_choice/color_choice_provider.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_icons.dart';
import '../../../theme/app_palette.dart';
import '../../../theme/app_sizes.dart';

/// Hộp giữa màn hình chọn màu giao diện; lưu được thì đóng và đổi màu ngay.
class ColorDialog extends ConsumerStatefulWidget {
  const ColorDialog({super.key});

  @override
  ConsumerState<ColorDialog> createState() => _ColorDialogState();
}

class _ColorDialogState extends ConsumerState<ColorDialog> {
  var _saveFailed = false;

  Future<void> _choose(AppColorChoice choice) async {
    final saved = await ref.read(colorChoiceProvider.notifier).choose(choice);
    if (!mounted) return;
    if (saved) return Navigator.pop(context);
    setState(() => _saveFailed = true);
  }

  @override
  Widget build(BuildContext context) {
    final chosen = ref.watch(colorChoiceProvider);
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
              Text(
                'Màu giao diện',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              for (final choice in AppColorChoice.values)
                ListTile(
                  selected: choice == chosen,
                  selectedTileColor: AppColors.brandSoft,
                  selectedColor: AppColors.brandStrong,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.rButton),
                  ),
                  onTap: () => _choose(choice),
                  leading: Icon(
                    choice == chosen ? AppIcons.radioOn : AppIcons.radioOff,
                  ),
                  title: Text(choice.label),
                  // Chấm màu của chính lựa chọn đó, không phải màu đang dùng
                  trailing: CircleAvatar(
                    radius: AppSizes.s12,
                    backgroundColor: choice.palette.brand,
                  ),
                ),
              if (_saveFailed)
                const StatusBanner(
                  message: 'Không lưu được màu. Hãy chọn lại.',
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
