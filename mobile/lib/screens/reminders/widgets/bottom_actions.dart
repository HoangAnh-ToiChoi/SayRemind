import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../constants/routes.dart';
import '../../../core/widgets/mic_button.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_icons.dart';
import '../../../theme/app_sizes.dart';

/// Đáy màn: ô cộng nằm ngay trên nút nói (hành động chính). Màn thấp thì hai
/// nút đứng cạnh nhau để danh sách còn chỗ.
class BottomActions extends StatelessWidget {
  const BottomActions({super.key});

  @override
  Widget build(BuildContext context) {
    final short =
        MediaQuery.sizeOf(context).height < AppSizes.shortScreenHeight;
    final mic = MicButton(onPressed: () => context.push(Routes.voice));
    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSizes.screenPadding,
            AppSizes.s8,
            AppSizes.screenPadding,
            short ? AppSizes.s8 : AppSizes.s24,
          ),
          child: short
              ? Row(
                  spacing: AppSizes.s12,
                  children: [
                    Expanded(child: mic),
                    const _AddButton(),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: AppSizes.s12,
                  children: [const _AddButton(), mic],
                ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton();

  @override
  Widget build(BuildContext context) {
    return IconButton.outlined(
      tooltip: 'Ghi lịch bằng tay',
      onPressed: () => context.push(Routes.reminderNew),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.line),
        fixedSize: const Size.square(AppSizes.addButton),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.rAddButton),
        ),
      ),
      iconSize: AppSizes.s24,
      icon: const Icon(AppIcons.add),
    );
  }
}
