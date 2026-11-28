import 'package:flutter/material.dart';

import 'confirm_dialog_frame.dart';

/// Hỏi hai bước trước khi xóa tài khoản. Bước cuối phải tích ô xác nhận, nên
/// bấm đúp ở bước đầu không thể xóa nhầm.
class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key, required this.onDelete});

  /// Trả câu lỗi, hoặc null khi đã xóa xong.
  final Future<String?> Function() onDelete;

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  var _lastStep = false;
  var _understood = false;
  var _busy = false;
  String? _error;

  Future<void> _delete() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    final error = await widget.onDelete();
    if (error == null) {
      // Đổi sang màn đăng nhập có thể đã gỡ hộp này rồi
      if (route != null && route.isActive) navigator.removeRoute(route);
      return;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final canDelete = _understood && !_busy;
    final confirmLast = _busy ? 'Đang xóa…' : 'Xóa vĩnh viễn';
    return PopScope(
      canPop: !_busy,
      child: ConfirmDialogFrame(
        title: _lastStep ? 'Xác nhận lần cuối' : 'Xóa tài khoản?',
        keepLabel: 'Giữ lại',
        confirmLabel: _lastStep ? confirmLast : 'Tiếp tục',
        error: _error,
        onKeep: _busy ? null : () => Navigator.pop(context),
        onConfirm: !_lastStep
            ? () => setState(() => _lastStep = true)
            : (canDelete ? _delete : null),
        children: _lastStep
            ? [
                CheckboxListTile(
                  value: _understood,
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _understood = value ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Tôi hiểu dữ liệu bị xóa hẳn, không lấy lại được.',
                  ),
                ),
              ]
            : const [
                Text(
                  'Tài khoản cùng toàn bộ lịch nhắc và cài đặt trên máy chủ '
                  'sẽ bị xóa. Báo thức trên máy này cũng bị hủy.',
                ),
              ],
      ),
    );
  }
}
