import '../../../core/permissions/app_permission.dart';

/// Dòng phụ của mục Kiểm tra báo thức. [granted] null khi chưa đọc xong.
({String text, bool needsAction}) permissionHint(
  Map<AppPermission, bool>? granted, {
  required bool failed,
}) {
  if (granted == null) {
    return failed
        ? (text: 'Không đọc được trạng thái quyền', needsAction: true)
        : (text: 'Đang kiểm tra quyền…', needsAction: false);
  }
  final missing = granted.values.where((value) => !value).length;
  return missing == 0
      ? (text: 'Máy đã sẵn sàng', needsAction: false)
      : (text: '$missing việc cần bật', needsAction: true);
}
