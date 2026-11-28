import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_permission.dart';
import 'device_permission_gateway.dart';
import 'guide_store.dart';
import 'permission_gateway.dart';

final permissionGatewayProvider = Provider<PermissionGateway>(
  (ref) => DevicePermissionGateway(),
);

final guideStoreProvider = Provider<GuideStore>(
  (ref) => const SecureGuideStore(),
);

/// Quyền nào đã bật. Dùng chung cho màn hướng dẫn và Kiểm tra báo thức.
final permissionsProvider =
    AsyncNotifierProvider.autoDispose<
      PermissionsNotifier,
      Map<AppPermission, bool>
    >(PermissionsNotifier.new);

class PermissionsNotifier extends AsyncNotifier<Map<AppPermission, bool>> {
  @override
  Future<Map<AppPermission, bool>> build() {
    // Người dùng bật quyền trong Cài đặt rồi quay lại app
    final lifecycle = AppLifecycleListener(onResume: () => unawaited(reload()));
    ref.onDispose(lifecycle.dispose);
    return _read(ref.watch(permissionGatewayProvider));
  }

  Future<Map<AppPermission, bool>> _read(PermissionGateway gateway) async => {
    for (final permission in AppPermission.values)
      permission: await gateway.isGranted(permission),
  };

  Future<void> reload() async {
    final gateway = ref.read(permissionGatewayProvider);
    final result = await AsyncValue.guard(() => _read(gateway));
    if (ref.mounted) state = result;
  }

  /// Lỗi của máy được ném cho nơi gọi báo.
  Future<void> request(AppPermission permission) async {
    await ref.read(permissionGatewayProvider).request(permission);
    if (ref.mounted) await reload();
  }
}
