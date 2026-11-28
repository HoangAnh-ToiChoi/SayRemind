import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../constants/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_icons.dart';
import '../../../theme/app_sizes.dart';

/// Báo ngay trên danh sách khi báo thức có thể không kêu đúng. Không tắt được:
/// chỉ biến mất khi đã bật đủ quyền.
class PermissionWarning extends StatelessWidget {
  const PermissionWarning({super.key, required this.missing});

  final int missing;

  @override
  Widget build(BuildContext context) {
    final message = Row(
      spacing: AppSizes.s12,
      children: [
        const Icon(AppIcons.warning, color: AppColors.warning),
        Expanded(
          child: Text(
            'Báo thức có thể không kêu đúng. Còn $missing quyền chưa bật.',
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: AppColors.warningInk),
          ),
        ),
      ],
    );
    final button = FilledButton(
      onPressed: () => context.push(Routes.alarmCheck),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.warningInk,
        minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
      ),
      child: const Text('Bật ngay'),
    );
    // Đo theo bề ngang màn: LayoutBuilder không đặt được trong màn rỗng
    final room = MediaQuery.sizeOf(context).width - AppSizes.screenPadding * 2;
    final narrow =
        room <
        MediaQuery.textScalerOf(context).scale(AppSizes.warningSideActionWidth);
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSizes.s12),
        decoration: BoxDecoration(
          color: AppColors.warningSoft,
          borderRadius: BorderRadius.circular(AppSizes.rField),
        ),
        child: narrow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSizes.s8,
                children: [message, button],
              )
            : Row(
                spacing: AppSizes.s12,
                children: [
                  Expanded(child: message),
                  button,
                ],
              ),
      ),
    );
  }
}
