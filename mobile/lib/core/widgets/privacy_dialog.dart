import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constants/privacy.dart';
import '../../theme/app_sizes.dart';
import 'slide_in.dart';

/// Mở từ màn đăng nhập và Cài đặt.
Future<void> showPrivacyDialog(BuildContext context) => showDialog<void>(
  context: context,
  builder: (_) => const SlideIn(child: PrivacyDialog()),
);

/// Tóm tắt dữ liệu app dùng; có địa chỉ trang đầy đủ thì cho sao chép.
class PrivacyDialog extends StatelessWidget {
  const PrivacyDialog({super.key, this.url = privacyPolicyUrl});

  final String url;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.all(AppSizes.s24),
      title: const Text('Quyền riêng tư'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSizes.s12,
        children: [
          for (final line in privacyPoints) Text(line),
          if (url.isNotEmpty) SelectableText(url),
        ],
      ),
      actions: [
        if (url.isNotEmpty)
          TextButton(
            onPressed: () => Clipboard.setData(ClipboardData(text: url)),
            child: const Text('Sao chép liên kết'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Đóng'),
        ),
      ],
    );
  }
}
