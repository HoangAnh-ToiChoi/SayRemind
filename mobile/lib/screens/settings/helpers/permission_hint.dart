import '../../../core/permissions/app_permission.dart';

/// Chữ của dòng vào Kiểm tra báo thức. [granted] null khi chưa đọc xong.
String allPermissionsLabel(
  Map<AppPermission, bool>? granted, {
  required bool failed,
}) {
  const label = 'Xem tất cả quyền';
  if (granted == null) {
    return failed
        ? '$label (không đọc được trạng thái)'
        : '$label (đang kiểm tra…)';
  }
  final on = granted.values.where((value) => value).length;
  return '$label ($on đã bật)';
}
