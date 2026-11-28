import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'local_notifier.dart';

const _details = NotificationDetails(
  android: AndroidNotificationDetails(
    'missed_reminders',
    'Lỡ hẹn',
    channelDescription: 'Báo những lịch đã qua giờ mà chưa kêu',
    importance: Importance.high,
    priority: Priority.high,
  ),
);

class PluginLocalNotifier implements LocalNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _init() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) => _guard(
    () => _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details,
    ),
  );

  @override
  Future<void> cancelAll() => _guard(_plugin.cancelAll);

  // Thông báo hỏng không được làm hỏng việc đặt báo thức hay đăng xuất
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await _init();
      await action();
    } on PlatformException catch (error) {
      debugPrint('Lỗi thông báo: ${error.code}');
    }
  }
}
