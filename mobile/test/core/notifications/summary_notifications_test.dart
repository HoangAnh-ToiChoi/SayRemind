import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/alarm_rules.dart';
import 'package:sayremind/core/local_db/reminder_cache.dart';
import 'package:sayremind/core/notifications/summary_notification_plan.dart';
import 'package:sayremind/core/notifications/summary_notification_scheduler.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/core/recurrence/wall_clock.dart';
import 'package:sayremind/core/settings/user_settings.dart';

import '../../../preview/fake_local_notifier.dart';
import '../../../preview/memory_reminder_store.dart';
import '../../../preview/memory_settings_store.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/fake_settings_service.dart';

void main() {
  final clock = WallClock('Asia/Ho_Chi_Minh');

  List<SummaryNotification> planAt(
    DateTime now, {
    UserSettings settings = sampleUserSettings,
  }) => planSummaryNotifications(
    const [],
    settings: settings,
    now: now,
    clock: clock,
  );

  group('kế hoạch thông báo', () {
    test('14 lần kế tiếp đúng giờ đã chọn; hôm nay đã qua giờ thì bỏ', () {
      // testNow là 12:00 giờ VN, giờ tóm tắt 07:00 đã qua
      final plan = planAt(testNow);

      expect(plan, hasLength(summaryDaysAhead));
      expect(plan.first.at, DateTime.utc(2026, 11, 29));
      expect(plan.last.at, DateTime.utc(2026, 12, 12));
    });

    test('giờ chưa tới thì có cả hôm nay', () {
      final plan = planAt(
        testNow,
        settings: sampleUserSettings.copyWith(summaryHour: 18),
      );

      expect(plan.first.at, DateTime.utc(2026, 11, 28, 11));
    });

    test('nội dung mỗi ngày là việc của đúng ngày đó', () {
      final plan = planSummaryNotifications(
        [
          reminderAt('mai', const Duration(days: 1), title: 'Nha sĩ'),
          reminderAt(
            'ngay',
            const Duration(hours: 1),
            title: 'Uống thuốc',
            repeat: Repeat.daily,
          ),
        ],
        settings: sampleUserSettings,
        now: testNow,
        clock: clock,
      );

      expect(plan[0].body, '12:00 Nha sĩ\n13:00 Uống thuốc');
      expect(plan[1].body, '13:00 Uống thuốc');
    });

    test('tắt tóm tắt thì không có gì', () {
      final plan = planAt(
        testNow,
        settings: sampleUserSettings.copyWith(summaryEnabled: false),
      );

      expect(plan, isEmpty);
    });

    test('mã không đụng báo thức, báo lỡ hẹn; mỗi ngày một mã ổn định', () {
      final plan = planAt(testNow);
      final later = planAt(testNow.add(const Duration(days: 1)));

      final ids = plan.map((n) => n.id).toSet();
      expect(ids, hasLength(summaryDaysAhead));
      for (final id in ids) {
        expect(isSummaryNotificationId(id), isTrue);
        expect(id, greaterThan(testAlarmId));
        expect(id, lessThanOrEqualTo(0x7fffffff));
      }
      expect(isSummaryNotificationId(testAlarmId), isFalse);
      expect(isSummaryNotificationId(fallbackAlarmId('x')), isFalse);
      expect(isSummaryNotificationId(missedNotificationId(5)), isFalse);
      expect(later.first.id, plan[1].id);
    });
  });

  group('đặt thông báo', () {
    late FakeLocalNotifier notifier;
    late MemorySettingsStore settings;
    late MemoryReminderStore store;
    late bool allowed;

    SummaryNotificationScheduler build() => SummaryNotificationScheduler(
      notifier: notifier,
      settings: settings,
      cache: ReminderCache(store),
      clock: clock,
      now: () => testNow,
      isAllowed: () => allowed,
    );

    setUp(() {
      notifier = FakeLocalNotifier();
      settings = MemorySettingsStore(sampleUserSettings);
      store = MemoryReminderStore([
        reminderAt('a', const Duration(days: 1), title: 'Nha sĩ'),
      ]);
      allowed = true;
    });

    test('đặt theo cài đặt đã lưu và bản lưu', () async {
      await build().reschedule();

      final notices = notifier.scheduled.values;
      expect(notices, hasLength(summaryDaysAhead));
      expect(notices.map((n) => n.body), contains('12:00 Nha sĩ'));
      expect(notices.map((n) => n.payload).toSet(), {summaryPayload});
    });

    test('chưa có cài đặt thì dùng mặc định 07:00', () async {
      settings.value = null;

      await build().reschedule();

      // 07:00 giờ VN là 00:00 UTC
      expect(notifier.scheduled.values.map((n) => n.at.hour).toSet(), {0});
    });

    test('đổi giờ rồi tắt: hủy cái cũ, không đụng thông báo khác', () async {
      final scheduler = build();
      await scheduler.reschedule();
      await notifier.schedule(
        id: 5,
        title: 'khác',
        body: '',
        at: testNow,
        payload: '',
      );

      settings.value = sampleUserSettings.copyWith(summaryHour: 8);
      await scheduler.reschedule();
      expect(
        notifier.scheduled.entries
            .where((e) => e.key != 5)
            .map((e) => e.value.at.hour)
            .toSet(),
        {1},
      );

      settings.value = sampleUserSettings.copyWith(summaryEnabled: false);
      await scheduler.reschedule();
      expect(notifier.scheduled.keys, [5]);
      expect(notifier.cancels, 0);
    });

    test('hủy hết thắng lệnh đặt đang xếp hàng', () async {
      final scheduler = build();

      await Future.wait([scheduler.reschedule(), scheduler.cancel()]);

      expect(notifier.scheduled, isEmpty);
    });

    test('đã đăng xuất thì không đặt', () async {
      allowed = false;

      await build().reschedule();

      expect(notifier.scheduled, isEmpty);
    });
  });

  test('UserSettings đọc, ghi đúng dạng server', () {
    UserSettings read(Object? time) => UserSettings.fromJson({
      'summary_time': time,
      'summary_enabled': false,
      'timezone': 'UTC',
    });

    final settings = read('06:05');
    expect((settings.summaryHour, settings.summaryMinute), (6, 5));
    expect(settings.toJson()['summary_time'], '06:05');
    for (final bad in ['25:00', '7h', null]) {
      expect(() => read(bad), throwsFormatException);
    }
  });
}
