// Đổi cài đặt báo thức từ một nút bấm, ở Cài đặt và ở trang hướng dẫn.
import 'package:flutter/material.dart';

import 'alarm_prefs_labels.dart';
import 'alarm_prefs_provider.dart';

/// Chạy [change]; kết quả không như người dùng chờ đợi thì báo.
Future<void> runPrefsChange(
  BuildContext context,
  Future<AlarmPrefsChange> Function() change,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = prefsChangeMessage(await change());
  if (message == null || !messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
