import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/permissions/app_permission.dart';
import 'package:sayremind/core/permissions/missing_permissions.dart';

void main() {
  Map<AppPermission, bool> without(Set<AppPermission> missing) => {
    for (final permission in AppPermission.values)
      permission: !missing.contains(permission),
  };

  test('chưa đọc xong hoặc đủ quyền thì không thiếu gì', () {
    expect(missingPermissions(null), isEmpty);
    expect(missingAlarmPermissions(without({})), isEmpty);
  });

  test('thiếu riêng micro không ảnh hưởng báo thức', () {
    final granted = without({AppPermission.microphone});

    expect(missingPermissions(granted), [AppPermission.microphone]);
    expect(missingAlarmPermissions(granted), isEmpty);
  });

  test('bốn quyền còn lại đều ảnh hưởng báo thức, giữ thứ tự', () {
    final granted = without({...AppPermission.values});

    expect(missingAlarmPermissions(granted), [
      AppPermission.notifications,
      AppPermission.exactAlarm,
      AppPermission.fullScreen,
      AppPermission.battery,
    ]);
  });
}
