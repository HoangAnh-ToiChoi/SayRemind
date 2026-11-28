import 'app_permission.dart';

/// Các quyền chưa bật, theo thứ tự hướng dẫn. Chưa đọc xong ([granted] null)
/// thì coi như không thiếu gì để khỏi báo nhầm.
List<AppPermission> missingPermissions(Map<AppPermission, bool>? granted) => [
  for (final permission in AppPermission.values)
    if (granted?[permission] == false) permission,
];

/// Thiếu quyền nào trong số này thì báo thức có thể không kêu đúng. Micro
/// không nằm trong đó: vẫn nhập tay được và chuông vẫn kêu.
List<AppPermission> missingAlarmPermissions(
  Map<AppPermission, bool>? granted,
) => [
  for (final permission in missingPermissions(granted))
    if (permission != AppPermission.microphone) permission,
];
