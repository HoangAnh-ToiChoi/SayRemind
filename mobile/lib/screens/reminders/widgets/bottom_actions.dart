import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../constants/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

/// Thanh dưới: thêm bằng tay và nút mic (hành động chính của màn).
class BottomActions extends StatelessWidget {
  const BottomActions({super.key});

  @override
  Widget build(BuildContext context) {
    final short =
        MediaQuery.sizeOf(context).height < AppSizes.shortScreenHeight;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.screenPadding,
            vertical: short ? AppSizes.s8 : AppSizes.screenPadding,
          ),
          child: Row(
            spacing: AppSizes.s12,
            children: [
              IconButton.outlined(
                tooltip: 'Thêm bằng tay',
                onPressed: () => context.push(Routes.reminderNew),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.ink,
                  side: const BorderSide(color: AppColors.line),
                  fixedSize: const Size.square(AppSizes.buttonHeightBottom),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.rCard),
                  ),
                ),
                icon: const Icon(Icons.add_rounded),
              ),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => context.push(Routes.voice),
                  style: FilledButton.styleFrom(
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(
                      AppSizes.micButtonHeight,
                    ),
                  ),
                  icon: const Icon(Icons.mic_none_rounded),
                  label: const Text('Nhấn và nói'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
