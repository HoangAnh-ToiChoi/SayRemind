import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';
import 'app_logo.dart';

/// Tấm trắng dưới đáy: tên app, lời giới thiệu, [children] (banner và nút) và
/// dòng chính sách.
class LoginPanel extends StatelessWidget {
  const LoginPanel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = AppColors.inkMuted;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.rSheet),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSizes.s16,
            children: [
              Row(
                spacing: AppSizes.s8,
                children: [
                  const AppLogo(),
                  Flexible(
                    child: Text(
                      'SayRemind',
                      style: text.titleSmall?.copyWith(color: AppColors.brand),
                    ),
                  ),
                ],
              ),
              Semantics(
                header: true,
                child: Text(
                  'Nói một câu.\nNhớ đúng giờ.',
                  style: AppText.loginTitle.copyWith(color: AppColors.ink),
                ),
              ),
              Text(
                'Nói ra việc cần nhớ, xem lại rồi bấm lưu. Tới giờ máy kêu '
                'như báo thức.',
                style: text.bodyLarge?.copyWith(color: muted),
              ),
              ...children,
              Text(
                'Khi tiếp tục, bạn đồng ý với Chính sách quyền riêng tư.',
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
