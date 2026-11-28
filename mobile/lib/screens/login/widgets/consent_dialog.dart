import 'package:flutter/material.dart';

import '../../../core/widgets/privacy_dialog.dart';
import '../../../core/widgets/slide_in.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_icons.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';
import 'consent_parts.dart';

/// Giải thích trước khi đăng nhập. Trả true khi người dùng đồng ý đi tiếp.
Future<bool> askLoginConsent(BuildContext context) async {
  final agreed = await showDialog<bool>(
    context: context,
    barrierColor: AppColors.consentScrim,
    builder: (_) => const SlideIn(child: ConsentDialog()),
  );
  return agreed ?? false;
}

class ConsentDialog extends StatelessWidget {
  const ConsentDialog({super.key});

  // Hộp đang đóng thì lần chạm thứ hai không được đóng luôn màn phía sau
  void _close(BuildContext context, bool agreed) {
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.pop(context, agreed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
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
              Semantics(
                header: true,
                child: Text(
                  'Vì sao cần đăng nhập?',
                  textAlign: TextAlign.center,
                  style: text.titleLarge,
                ),
              ),
              Text(
                'Để lịch của bạn không mất theo chiếc điện thoại.',
                textAlign: TextAlign.center,
                style: muted,
              ),
              const ConsentReason(
                icon: AppIcons.backup,
                title: 'Sao lưu',
                message:
                    'Lịch lưu trên máy chủ theo tài khoản. Đổi máy hay cài '
                    'lại vẫn còn.',
              ),
              const ConsentReason(
                icon: AppIcons.protect,
                title: 'Bảo vệ dữ liệu',
                message: 'Qua app, chỉ tài khoản của bạn mở được lịch của bạn.',
              ),
              const ConsentPromises(),
              const ConsentDataNote(),
              TextButton(
                onPressed: () => showPrivacyDialog(context),
                child: const Text(
                  'Xem chính sách quyền riêng tư',
                  textAlign: TextAlign.center,
                ),
              ),
              FilledButton(
                onPressed: () => _close(context, true),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(
                    AppSizes.buttonHeightBottom,
                  ),
                  textStyle: AppText.button,
                ),
                child: const Text(
                  'Đồng ý, tiếp tục với Google',
                  textAlign: TextAlign.center,
                ),
              ),
              TextButton(
                onPressed: () => _close(context, false),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.inkMuted,
                ),
                child: const Text('Để sau'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
