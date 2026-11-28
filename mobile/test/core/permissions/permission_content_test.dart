import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/permissions/app_permission.dart';
import 'package:sayremind/core/permissions/permission_content.dart';

void main() {
  test('mỗi quyền có đủ chữ; nút là Cho phép hoặc Mở cài đặt', () {
    for (final permission in AppPermission.values) {
      final content = permissionContent(permission);
      expect(content.name, isNotEmpty);
      expect(content.title, isNotEmpty);
      expect(content.reason, isNotEmpty);
      expect(content.howTo, contains(content.actionLabel));
    }
    expect(
      permissionContent(AppPermission.exactAlarm).actionLabel,
      'Mở cài đặt',
    );
    expect(permissionContent(AppPermission.microphone).actionLabel, 'Cho phép');
  });

  test('đã bật và chưa bật khác cả chữ lẫn biểu tượng', () {
    final on = permissionStatusView(granted: true);
    final off = permissionStatusView(granted: false);

    expect(on.label, 'Đã bật');
    expect(on.icon, Icons.check_rounded);
    expect(on.canEnable, isFalse);
    expect(off.label, 'Chưa bật');
    expect(off.icon, Icons.priority_high_rounded);
    expect(off.canEnable, isTrue);
  });

  test('câu tổng kết đếm mục chưa bật', () {
    expect(
      permissionSummary({AppPermission.battery: true}),
      'Máy đã sẵn sàng để báo thức kêu.',
    );
    expect(
      permissionSummary({
        AppPermission.battery: false,
        AppPermission.fullScreen: false,
        AppPermission.microphone: true,
      }),
      startsWith('Còn 2 mục chưa bật.'),
    );
  });
}
