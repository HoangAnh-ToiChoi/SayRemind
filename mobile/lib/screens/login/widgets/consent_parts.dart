// Các khối nội dung của hộp "Vì sao cần đăng nhập?".
import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';

const _promises = [
  'Không biết mật khẩu Google của bạn.',
  'Không bán dữ liệu, không quảng cáo, không gắn công cụ theo dõi.',
  'Bạn xóa được tài khoản và lịch trên máy chủ ngay trong Cài đặt.',
];

class ConsentReason extends StatelessWidget {
  const ConsentReason({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSizes.s12),
      decoration: BoxDecoration(
        color: AppColors.brandSoft,
        borderRadius: BorderRadius.circular(AppSizes.rField),
      ),
      child: Row(
        spacing: AppSizes.s12,
        children: [
          CircleAvatar(
            radius: AppSizes.benefitMark / 2,
            backgroundColor: AppColors.surface,
            child: Icon(icon, color: AppColors.brand),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSizes.s4,
              children: [
                Text(title, style: text.titleSmall),
                Text(
                  message,
                  style: text.bodySmall?.copyWith(color: AppColors.inkSoft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ConsentPromises extends StatelessWidget {
  const ConsentPromises({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSizes.s4,
      children: [
        Text('SayRemind cam kết', style: text.titleSmall),
        for (final promise in _promises)
          Text(
            '• $promise',
            style: text.bodySmall?.copyWith(color: AppColors.inkSoft),
          ),
      ],
    );
  }
}

class ConsentDataNote extends StatelessWidget {
  const ConsentDataNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.s12),
      decoration: BoxDecoration(
        color: AppColors.chip,
        borderRadius: BorderRadius.circular(AppSizes.rCard),
      ),
      child: Text(
        'App nhận email, tên và ảnh đại diện Google. Khi dùng giọng nói, âm '
        'thanh có thể được dịch vụ nhận giọng nói của máy xử lý; câu bạn nói '
        'và các lịch gần đây được gửi tới AI Google Gemini.',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: AppColors.inkSoft),
      ),
    );
  }
}
