import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/core/recurrence/wall_clock.dart';
import 'package:sayremind/core/reminders/reminder.dart';
import 'package:sayremind/screens/reminders/helpers/group_reminders.dart';

import '../../../helpers/fake_reminder_service.dart';

void main() {
  final clock = WallClock('Asia/Ho_Chi_Minh');

  ReminderGroups group(List<Reminder> items) =>
      groupReminders(items, now: testNow, clock: clock);

  List<String> ids(List<ReminderEntry> entries) =>
      entries.map((e) => e.reminder.id).toList();

  test('chia nhóm và xếp theo giờ, lịch lỡ đứng đầu nhóm cuối', () {
    final groups = group([
      reminderAt('maiMot', const Duration(days: 2)),
      reminderAt('toiNay', const Duration(hours: 8)),
      reminderAt('chieuNay', const Duration(hours: 3)),
      reminderAt('lo', const Duration(hours: -1)),
      reminderAt('tuan', const Duration(days: 3), repeat: Repeat.weekly),
    ]);

    expect(ids(groups.today), ['chieuNay', 'toiNay']);
    expect(ids(groups.upcoming), ['maiMot']);
    expect(ids(groups.repeatingOrMissed), ['lo', 'tuan']);
    expect(groups.repeatingOrMissed.first.missed, isTrue);
    expect(groups.lastTitle, 'Lặp lại hoặc đã lỡ');
    expect(groups.next?.reminder.id, 'chieuNay');
  });

  test('lịch lặp tính theo lần kế tiếp', () {
    final groups = group([
      // Gốc từ hôm qua, còn lần tối nay
      reminderAt('conHomNay', const Duration(hours: -16), repeat: Repeat.daily),
      // Lần hôm nay đã qua: lần kế là ngày mai
      reminderAt('quaRoi', const Duration(hours: -25), repeat: Repeat.daily),
    ]);

    expect(ids(groups.today), ['conHomNay']);
    expect(ids(groups.repeatingOrMissed), ['quaRoi']);
    expect(groups.repeatingOrMissed.single.missed, isFalse);
    expect(groups.lastTitle, 'Lặp lại');
  });

  test('ranh giới ngày theo múi giờ, không theo UTC', () {
    // 23:30 hôm nay và 00:30 ngày mai giờ Việt Nam đều là 28/11 giờ UTC
    final groups = group([
      reminderAt('truocNuaDem', const Duration(hours: 11, minutes: 30)),
      reminderAt('sauNuaDem', const Duration(hours: 12, minutes: 30)),
    ]);

    expect(ids(groups.today), ['truocNuaDem']);
    expect(ids(groups.upcoming), ['sauNuaDem']);
  });

  test('đúng giờ hẹn là đã lỡ, lịch đã xong bị bỏ', () {
    final groups = group([
      reminderAt('dungGio', Duration.zero),
      Reminder(id: 'xong', title: 'x', remindAt: testNow, done: true),
    ]);

    expect(ids(groups.repeatingOrMissed), ['dungGio']);
    expect(groups.lastTitle, 'Đã lỡ');
    expect(groups.next, isNull);
  });

  test('danh sách trống', () {
    expect(group([]).isEmpty, isTrue);
  });
}
