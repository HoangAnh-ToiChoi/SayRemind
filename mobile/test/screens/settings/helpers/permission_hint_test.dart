import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/permissions/app_permission.dart';
import 'package:sayremind/screens/settings/helpers/permission_hint.dart';

void main() {
  test('đếm quyền đã bật', () {
    final label = allPermissionsLabel({
      AppPermission.microphone: false,
      AppPermission.battery: true,
      AppPermission.notifications: true,
    }, failed: false);

    expect(label, 'Xem tất cả quyền (2 đã bật)');
  });

  test('đang đọc và đọc lỗi nói khác nhau', () {
    expect(
      allPermissionsLabel(null, failed: false),
      'Xem tất cả quyền (đang kiểm tra…)',
    );
    expect(
      allPermissionsLabel(null, failed: true),
      'Xem tất cả quyền (không đọc được trạng thái)',
    );
  });
}
