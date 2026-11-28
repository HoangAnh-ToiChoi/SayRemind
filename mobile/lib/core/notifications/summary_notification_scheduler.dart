import 'package:flutter/foundation.dart';

import '../local_db/reminder_cache.dart';
import '../recurrence/wall_clock.dart';
import '../settings/settings_store.dart';
import '../settings/user_settings.dart';
import 'local_notifier.dart';
import 'summary_notification_plan.dart';

export 'summary_notification_plan.dart' show summaryPayload;

/// Đặt thông báo tóm tắt theo cài đặt và bản lưu trên máy.
class SummaryNotificationScheduler {
  SummaryNotificationScheduler({
    required this._notifier,
    required this._settings,
    required this._cache,
    required this._clock,
    required this._now,
    required this._isAllowed,
  });

  final LocalNotifier _notifier;
  final SettingsStore _settings;
  final ReminderCache _cache;
  final WallClock _clock;
  final DateTime Function() _now;

  /// false khi đã đăng xuất.
  final bool Function() _isAllowed;

  Future<void> _queue = Future.value();
  // Tăng khi hủy hết: lệnh đặt xếp hàng trước đó không được đặt lại
  int _generation = 0;

  Future<void> reschedule() {
    final generation = _generation;
    bool cancelled() => generation != _generation || !_isAllowed();
    return _enqueue(() async {
      if (cancelled()) return;
      final settings =
          await _settings.read() ?? UserSettings.defaults(_clock.timezone);
      final reminders = await _cache.readAll();
      await _clearPending();
      final plan = planSummaryNotifications(
        reminders,
        settings: settings,
        now: _now().toUtc(),
        clock: _clock,
      );
      for (final notice in plan) {
        if (cancelled()) return;
        await _notifier.schedule(
          id: notice.id,
          title: notice.title,
          body: notice.body,
          at: notice.at,
          payload: summaryPayload,
        );
      }
    });
  }

  Future<void> cancel() {
    _generation++;
    return _enqueue(_clearPending);
  }

  // Chỉ hủy cái đang chờ: thông báo sáng nay đã hiện thì để người dùng xem
  Future<void> _clearPending() async {
    for (final id in await _notifier.pendingIds()) {
      if (isSummaryNotificationId(id)) await _notifier.cancel(id);
    }
  }

  // Chạy lần lượt; thông báo hỏng không được làm hỏng nơi gọi
  Future<void> _enqueue(Future<void> Function() task) {
    return _queue = _queue.then((_) async {
      try {
        await task();
      } on Object catch (error) {
        debugPrint('Không đặt được thông báo tóm tắt: ${error.runtimeType}');
      }
    });
  }
}
