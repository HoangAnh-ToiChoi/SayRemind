import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/permissions/app_permission.dart';
import 'package:sayremind/screens/settings/helpers/permission_hint.dart';

void main() {
  test('đếm quyền còn thiếu', () {
    final hint = permissionHint({
      AppPermission.microphone: false,
      AppPermission.battery: false,
      AppPermission.notifications: true,
    }, failed: false);

    expect(hint, (text: '2 việc cần bật', needsAction: true));
  });

  test('đủ quyền, đang đọc, đọc lỗi', () {
    expect(
      permissionHint({AppPermission.battery: true}, failed: false).needsAction,
      isFalse,
    );
    expect(permissionHint(null, failed: false).needsAction, isFalse);
    expect(permissionHint(null, failed: true).needsAction, isTrue);
  });
}
