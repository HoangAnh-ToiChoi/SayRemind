import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_permission.dart';
import 'permissions_provider.dart';

/// Xin quyền từ một nút bấm; máy báo lỗi thì chỉ người dùng đường làm tay.
Future<void> requestPermission(
  BuildContext context,
  WidgetRef ref,
  AppPermission permission,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(permissionsProvider.notifier).request(permission);
  } on PlatformException catch (error) {
    debugPrint('Không xin được quyền: ${error.code}');
    if (!messenger.mounted) return;
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Chưa mở được. Bạn bật trong Cài đặt của máy, mục SayRemind nhé.',
        ),
      ),
    );
  }
}
