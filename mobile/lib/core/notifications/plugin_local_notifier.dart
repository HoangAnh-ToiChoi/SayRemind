import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'local_notifier.dart';
import 'status_bar_icon.dart';

// Chữ thông báo có tên lịch: màn khóa có bảo vệ không được hiện ra
@visibleForTesting
const missedDetails = NotificationDetails(
  android: AndroidNotificationDetails(
    'missed_reminders',
    'Lỡ hẹn',
    channelDescription: 'Báo những lịch đã qua giờ mà chưa kêu',
    importance: Importance.high,
    priority: Priority.high,
    visibility: NotificationVisibility.private,
  ),
);

const _exactDenied = 'exact_alarms_not_permitted';

// Chữ dài (danh sách việc) phải mở rộng được trên thông báo
@visibleForTesting
NotificationDetails summaryDetails(String body) => NotificationDetails(
  android: AndroidNotificationDetails(
    'morning_summary',
    'Tóm tắt buổi sáng',
    channelDescription: 'Danh sách việc trong ngày',
    visibility: NotificationVisibility.private,
    styleInformation: BigTextStyleInformation(body),
  ),
);

class PluginLocalNotifier implements LocalNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<String>.broadcast();
  Future<void>? _ready;
  var _launchReported = false;

  Future<void> _init() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings(statusBarIcon),
    ),
    onDidReceiveNotificationResponse: (response) {
      final payload = response.payload;
      if (payload != null) _taps.add(payload);
    },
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
      notificationDetails: missedDetails,
    ),
  );

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    required String payload,
  }) => _guard(() async {
    Future<void> put(AndroidScheduleMode mode) => _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      payload: payload,
      // Mốc UTC: giờ địa phương đã được đổi sẵn khi lập kế hoạch
      scheduledDate: tz.TZDateTime.from(at, tz.UTC),
      notificationDetails: summaryDetails(body),
      androidScheduleMode: mode,
    );
    try {
      await put(AndroidScheduleMode.exactAllowWhileIdle);
    } on PlatformException catch (error) {
      if (error.code != _exactDenied) rethrow;
      // Chưa cho báo thức đúng giờ: chấp nhận trễ vài phút
      await put(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  });

  @override
  Future<Set<int>> pendingIds() async {
    var ids = <int>{};
    await _guard(() async {
      final pending = await _plugin.pendingNotificationRequests();
      ids = {for (final request in pending) request.id};
    });
    return ids;
  }

  @override
  Future<void> cancel(int id) => _guard(() => _plugin.cancel(id: id));

  @override
  Future<void> cancelAll() => _guard(_plugin.cancelAll);

  @override
  Stream<String> get taps => Stream.multi((listener) {
    final subscription = _taps.stream.listen(listener.add);
    listener.onCancel = subscription.cancel;
    unawaited(_guard(() => _reportLaunch(listener.add)));
  });

  // App được mở bằng cách chạm thông báo: báo lại đúng một lần
  Future<void> _reportLaunch(void Function(String payload) report) async {
    if (_launchReported) return;
    _launchReported = true;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch == null || !launch.didNotificationLaunchApp) return;
    final payload = launch.notificationResponse?.payload;
    if (payload != null) report(payload);
  }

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
