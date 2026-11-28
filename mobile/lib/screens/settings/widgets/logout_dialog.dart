import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import 'confirm_dialog_frame.dart';

class LogoutDialog extends StatefulWidget {
  const LogoutDialog({super.key, required this.unsent, required this.onLogout});

  /// Số nút Xong chưa gửi được, sẽ mất khi đăng xuất.
  final int unsent;
  final Future<void> Function() onLogout;

  @override
  State<LogoutDialog> createState() => _LogoutDialogState();
}

class _LogoutDialogState extends State<LogoutDialog> {
  var _busy = false;

  Future<void> _confirm() async {
    if (_busy) return;
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    await widget.onLogout();
    // Đổi sang màn đăng nhập có thể đã gỡ hộp này rồi
    if (route != null && route.isActive) navigator.removeRoute(route);
  }

  @override
  Widget build(BuildContext context) {
    final unsent = widget.unsent;
    return PopScope(
      canPop: !_busy,
      child: ConfirmDialogFrame(
        title: 'Đăng xuất?',
        keepLabel: 'Ở lại',
        confirmLabel: _busy ? 'Đang đăng xuất…' : 'Đăng xuất',
        onKeep: _busy ? null : () => Navigator.pop(context),
        onConfirm: _busy ? null : _confirm,
        children: [
          const Text(
            'Báo thức và lịch lưu trên máy này sẽ bị xóa. Lịch trên tài khoản '
            'vẫn còn, đăng nhập lại là có.',
          ),
          if (unsent > 0)
            Text(
              'Còn $unsent lần bấm Xong chưa gửi lên máy chủ. Đăng xuất bây '
              'giờ thì các lịch đó vẫn được tính là chưa xong.',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: AppColors.warning),
            ),
        ],
      ),
    );
  }
}
