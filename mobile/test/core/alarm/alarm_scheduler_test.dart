import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/alarm_scheduler.dart';
import 'package:sayremind/core/alarm/scheduled_alarm.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/core/reminders/reminder.dart';

import '../../../preview/fake_alarm_gateway.dart';
import '../../helpers/fake_reminder_service.dart';

void main() {
  late MemoryAlarmGateway gateway;

  AlarmScheduler build([Iterable<ScheduledAlarm> saved = const []]) {
    gateway = MemoryAlarmGateway(saved);
    return AlarmScheduler(
      gateway: gateway,
      alarmIds: () async => {'a': 1, 'b': 2},
      timezone: 'Asia/Ho_Chi_Minh',
      clock: () => testNow,
    );
  }

  ScheduledAlarm alarmOf(
    Reminder reminder,
    int id,
    Duration after, {
    bool snoozed = false,
  }) => ScheduledAlarm.forReminder(
    reminder,
    id: id,
    at: testNow.add(after),
    snoozed: snoozed,
  );

  test('đặt đúng thời điểm với mã trong bản lưu', () async {
    final scheduler = build();

    await scheduler.syncAll([reminderAt('a', const Duration(hours: 2))]);

    expect(gateway.alarms.keys, [1]);
    expect(gateway.alarms[1]?.at, testNow.add(const Duration(hours: 2)));
    expect(gateway.alarms[1]?.title, 'Lịch a');
  });

  test('hủy báo thức cũ của lịch không còn', () async {
    final old = reminderAt('cu', const Duration(hours: 1));
    final scheduler = build([alarmOf(old, 9, const Duration(hours: 1))]);

    await scheduler.syncAll([reminderAt('b', const Duration(hours: 2))]);

    expect(gateway.alarms.keys, [2]);
  });

  test('lịch lặp đã qua thì đặt lần kế tiếp, lịch một lần thì thôi', () async {
    final scheduler = build();

    await scheduler.syncAll([
      reminderAt('a', const Duration(hours: -1), repeat: Repeat.daily),
      reminderAt('b', const Duration(hours: -1)),
    ]);

    expect(gateway.alarms.keys, [1]);
    expect(gateway.alarms[1]?.at, testNow.add(const Duration(hours: 23)));
  });

  test('không đụng chuông đang kêu và chuông thử', () async {
    final ringing = reminderAt('a', const Duration(minutes: -5));
    final scheduler = build();
    gateway.alarms[1] = alarmOf(ringing, 1, const Duration(minutes: -5));
    gateway.ringing.add(1);
    await scheduler.scheduleTest();
    gateway.calls.clear();

    await scheduler.syncAll([]);

    expect(gateway.alarms.keys, unorderedEquals([1, testAlarmId]));
    expect(gateway.calls, isEmpty);
  });

  test('snooze đặt lại sau 10 phút', () async {
    final reminder = reminderAt('a', Duration.zero);
    final alarm = alarmOf(reminder, 1, Duration.zero);
    final scheduler = build([alarm]);
    gateway.ringing.add(1);

    await scheduler.snooze(alarm);

    expect(gateway.alarms[1]?.at, testNow.add(const Duration(minutes: 10)));
    expect(gateway.alarms[1]?.snoozed, isTrue);
  });

  test('đồng bộ giữ lần Hoãn, đổi giờ lịch thì bỏ lần Hoãn', () async {
    final reminder = reminderAt('a', const Duration(minutes: -3));
    final scheduler = build([alarmOf(reminder, 1, Duration.zero)]);
    gateway.ringing.add(1);
    await scheduler.snooze(alarmOf(reminder, 1, Duration.zero));

    await scheduler.syncAll([reminder]);
    expect(gateway.alarms[1]?.at, testNow.add(const Duration(minutes: 10)));

    await scheduler.syncAll([reminderAt('a', const Duration(hours: 5))]);
    expect(gateway.alarms[1]?.at, testNow.add(const Duration(hours: 5)));
    expect(gateway.alarms[1]?.snoozed, isFalse);
  });

  test('xong lịch lặp thì đặt lần kế tiếp, một lần thì tắt hẳn', () async {
    final daily = reminderAt('a', Duration.zero, repeat: Repeat.daily);
    final once = reminderAt('b', Duration.zero);
    final scheduler = build([
      alarmOf(daily, 1, Duration.zero),
      alarmOf(once, 2, Duration.zero),
    ]);
    // Lúc mở app hai chuông này đang kêu, không phải lỡ hẹn
    gateway.ringing.addAll([1, 2]);

    await scheduler.finish(alarmOf(daily, 1, Duration.zero));
    await scheduler.finish(alarmOf(once, 2, Duration.zero));

    expect(gateway.alarms.keys, [1]);
    expect(gateway.alarms[1]?.at, testNow.add(const Duration(days: 1)));
  });

  test('lỡ hẹn: quá giờ, không kêu; báo một lần', () async {
    final missed = reminderAt('a', const Duration(hours: -2));
    final justDue = reminderAt('b', const Duration(seconds: -20));
    final later = reminderAt('d', const Duration(hours: 1));
    final scheduler = build([
      alarmOf(missed, 1, const Duration(hours: -2)),
      alarmOf(justDue, 2, const Duration(seconds: -20)),
      alarmOf(later, 4, const Duration(hours: 1)),
    ]);

    final result = await scheduler.start();

    expect(result.map((a) => a.reminderId), ['a']);
    expect(gateway.alarms.keys, unorderedEquals([2, 4]));
    expect(await scheduler.start(), same(result));
  });

  test('chuông đang kêu không bị coi là lỡ', () async {
    final ringing = reminderAt('c', const Duration(hours: -1));
    final scheduler = build([alarmOf(ringing, 3, const Duration(hours: -1))]);
    gateway.ringing.add(3);

    expect(await scheduler.start(), isEmpty);
    expect(gateway.alarms.keys, [3]);
  });

  test('chỉ trả báo thức đang kêu hoặc đã tới giờ', () async {
    final now = reminderAt('a', Duration.zero);
    final later = reminderAt('b', const Duration(hours: 1));
    final scheduler = build([
      alarmOf(now, 1, Duration.zero),
      alarmOf(later, 2, const Duration(hours: 1)),
    ]);

    expect((await scheduler.findActive('a'))?.id, 1);
    expect(await scheduler.findActive('b'), isNull);
    expect(await scheduler.findActive('khong-co'), isNull);
  });

  test(
    'đang có chuông kêu: báo thức tới giờ đang xếp hàng không bị hủy',
    () async {
      // Máy xếp hàng b sau a nên b không nằm trong ringingIds
      final a = reminderAt('a', const Duration(minutes: -5));
      final b = reminderAt(
        'b',
        const Duration(minutes: -5),
        repeat: Repeat.daily,
      );
      final scheduler = build([
        alarmOf(a, 1, const Duration(minutes: -5)),
        alarmOf(b, 2, const Duration(minutes: -5)),
      ]);
      gateway.ringing.add(1);

      final missed = await scheduler.start();
      await scheduler.syncAll([a, b]);

      expect(missed, isEmpty);
      expect(gateway.calls, isEmpty);
      expect(gateway.alarms[2]?.at, testNow.add(const Duration(minutes: -5)));
    },
  );

  test('hủy hết thì lệnh đồng bộ đang chờ không đặt lại', () async {
    final scheduler = build();

    final sync = scheduler.syncAll([reminderAt('a', const Duration(hours: 1))]);
    final cancel = scheduler.cancelAll();
    await Future.wait([sync, cancel]);

    expect(gateway.alarms, isEmpty);
  });

  // Chuông kêu chen vào lúc đang đăng xuất: màn còn nút sau khi máy đã xóa
  for (final action in ['snooze', 'finish']) {
    test('đã hủy hết thì $action trên chuông cũ không đặt lại', () async {
      final daily = reminderAt('a', Duration.zero, repeat: Repeat.daily);
      final alarm = alarmOf(daily, 1, Duration.zero);
      final scheduler = build([alarm]);
      gateway.ringing.add(1);
      await scheduler.start();

      // Xếp hàng trước khi cancelAll chạy xong: vẫn phải thấy là đã hủy
      final cancel = scheduler.cancelAll();
      if (action == 'snooze') {
        expect(await scheduler.snooze(alarm), isNull);
      } else {
        expect(await scheduler.finish(alarm), isFalse);
      }
      await cancel;

      expect(gateway.alarms, isEmpty);
      expect(gateway.calls.where((call) => call.startsWith('set')), isEmpty);
    });
  }

  test('chuông đang kêu còn trên máy thì Hoãn đặt lại được', () async {
    final alarm = alarmOf(reminderAt('a', Duration.zero), 1, Duration.zero);
    final scheduler = build([alarm]);
    gateway.ringing.add(1);

    expect(await scheduler.snooze(alarm), isNotNull);

    expect(gateway.calls, ['stop 1', 'set 1']);
  });

  test('payload đọc lại đủ trường; payload lạ thì bỏ', () {
    final alarm = alarmOf(
      reminderAt('a', Duration.zero, repeat: Repeat.weekly),
      1,
      Duration.zero,
      snoozed: true,
    );

    final read = ScheduledAlarm.fromPayload(
      alarm.toPayload(),
      id: 1,
      at: alarm.at,
    );

    expect(read?.reminderId, 'a');
    expect(read?.repeat, Repeat.weekly);
    expect(read?.snoozed, isTrue);
    expect(ScheduledAlarm.fromPayload('abc', id: 1, at: alarm.at), isNull);
    expect(ScheduledAlarm.fromPayload(null, id: 1, at: alarm.at), isNull);
  });

  test('mã dự phòng ổn định, không trùng mã tự tăng và mã thử', () {
    expect(fallbackAlarmId('abc'), fallbackAlarmId('abc'));
    expect(fallbackAlarmId('abc'), greaterThanOrEqualTo(0x40000000));
    expect(fallbackAlarmId('abc'), lessThan(testAlarmId));
  });

  group('đặt lại khi đổi chuông, kiểu báo', () {
    final reminder = reminderAt('a', const Duration(hours: 1));

    test('đặt lại mọi báo thức đang chờ, giữ giờ Hoãn và chuông thử', () async {
      final scheduler = build([
        alarmOf(reminder, 1, const Duration(minutes: 7), snoozed: true),
      ]);
      await scheduler.scheduleTest();
      gateway.calls.clear();

      await scheduler.rearm((_) async {});

      expect(gateway.calls, unorderedEquals(['set 1', 'set $testAlarmId']));
      expect(gateway.alarms[1]?.at, testNow.add(const Duration(minutes: 7)));
      expect(gateway.alarms[1]?.snoozed, isTrue);
    });

    test('không đụng chuông đang kêu, đang xếp hàng, sắp kêu', () async {
      final scheduler = build([
        alarmOf(reminder, 1, Duration.zero),
        alarmOf(reminderAt('b', Duration.zero), 2, Duration.zero),
        alarmOf(reminderAt('c', Duration.zero), 3, const Duration(seconds: 3)),
      ]);
      gateway.ringing.add(1);

      await scheduler.rearm((_) async {});

      expect(gateway.calls, isEmpty);
      expect(gateway.ringing, {1});
    });

    test('dọn bản sao sau khi đặt lại, biết file nào còn dùng', () async {
      final scheduler = build([alarmOf(reminder, 1, const Duration(hours: 1))]);
      gateway.soundsInUse.add('/copies/old');
      final seen = <Object>[];

      await scheduler.rearm((inUse) async {
        seen.addAll([...gateway.calls, ...inUse]);
      });

      expect(seen, ['set 1', '/copies/old']);
    });

    test(
      'hủy hết (đăng xuất) thì lần đặt lại xếp hàng trước đó bỏ qua',
      () async {
        final scheduler = build([
          alarmOf(reminder, 1, const Duration(hours: 1)),
        ]);

        final rearm = scheduler.rearm((_) async {});
        await scheduler.cancelAll();
        await rearm;

        expect(gateway.calls, ['stopAll']);
      },
    );
  });
}
