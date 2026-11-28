import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

import 'app_permission.dart';
import 'permission_gateway.dart';

// permission_handler không đọc được quyền toàn màn hình: MainActivity.kt trả lời
const _channel = MethodChannel('sayremind/permissions');

class DevicePermissionGateway implements PermissionGateway {
  @override
  Future<bool> isGranted(AppPermission permission) async {
    final handled = _handled(permission);
    if (handled != null) return handled.isGranted;
    return await _channel.invokeMethod<bool>('canUseFullScreenIntent') ?? false;
  }

  @override
  Future<void> request(AppPermission permission) async {
    final handled = _handled(permission);
    if (handled == null) {
      await FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestFullScreenIntentPermission();
      return;
    }
    final status = await handled.request();
    // Đã từ chối hẳn thì Android không hiện hộp hỏi nữa
    if (status.isPermanentlyDenied) await openAppSettings();
  }

  /// null: quyền toàn màn hình, đi đường riêng.
  Permission? _handled(AppPermission permission) => switch (permission) {
    AppPermission.microphone => Permission.microphone,
    AppPermission.notifications => Permission.notification,
    AppPermission.exactAlarm => Permission.scheduleExactAlarm,
    AppPermission.battery => Permission.ignoreBatteryOptimizations,
    AppPermission.fullScreen => null,
  };
}
