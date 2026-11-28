import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/core/recurrence/wall_clock.dart';
import 'package:sayremind/core/reminders/reminder.dart';
import 'package:sayremind/core/summary/day_agenda.dart';
import 'package:sayremind/core/summary/summary_text.dart';

import '../../helpers/fake_reminder_service.dart';

void main() {
  final clock = WallClock('Asia/Ho_Chi_Minh');
  // 28/11/2026 giờ Việt Nam
  final day = DateTime.utc(2026, 11, 28);

  List<AgendaEntry> agenda(List<Reminder> reminders) =>
      agendaOn(reminders, day, clock);

  test('lấy lịch trong ngày, cả giờ đã qua, xếp theo giờ', () {
    final result = agenda([
      reminderAt('toi', const Duration(hours: 6)),
      reminderAt('sang', const Duration(hours: -6)),
      reminderAt('mai', const Duration(days: 1)),
      reminderAt('homqua', const Duration(days: -1)),
    ]);

    expect(result.map((e) => e.reminder.id), ['sang', 'toi']);
    expect(result.first.wall.hour, 6);
  });

  test('nửa đêm đầu ngày thuộc ngày đó, nửa đêm sau thì không', () {
    final result = agenda([
      reminderAt('dau', const Duration(hours: -12)),
      reminderAt('sau', const Duration(hours: 12)),
    ]);

    expect(result.map((e) => e.reminder.id), ['dau']);
  });

  test('lịch lặp tính đúng lần kêu của ngày; lịch đã xong thì bỏ', () {
    final result = agenda([
      reminderAt('ngay', const Duration(days: -10), repeat: Repeat.daily),
      reminderAt('tuan', const Duration(days: -6), repeat: Repeat.weekly),
      Reminder(id: 'xong', title: 'Xong rồi', remindAt: testNow, done: true),
    ]);

    expect(result.map((e) => e.reminder.id), ['ngay']);
  });

  group('chữ thông báo', () {
    test('không có việc', () {
      final content = summaryNotificationContent(const []);

      expect(content.title, 'Lịch hôm nay');
      expect(content.body, 'Hôm nay bạn không có lịch nào.');
    });

    test('có việc: đếm và liệt kê giờ + tên', () {
      final content = summaryNotificationContent(
        agenda([reminderAt('a', const Duration(hours: 3), title: 'Họp')]),
      );

      expect(content.title, 'Hôm nay có 1 việc');
      expect(content.body, '15:00 Họp');
    });

    test('nhiều việc thì cắt bớt và ghi số còn lại', () {
      final content = summaryNotificationContent(
        agenda([
          for (var i = 0; i < 7; i++) reminderAt('$i', Duration(minutes: i)),
        ]),
      );

      expect(content.title, 'Hôm nay có 7 việc');
      expect('\n'.allMatches(content.body), hasLength(5));
      expect(content.body, endsWith('và 2 việc khác'));
    });

    test('câu đọc danh sách thô', () {
      expect(
        spokenAgenda([(title: 'Họp', wall: DateTime.utc(2026, 11, 28, 15))]),
        'Hôm nay bạn có 1 việc. Lúc 15:00, Họp.',
      );
      expect(spokenAgenda(const []), 'Hôm nay bạn không có lịch nào.');
    });
  });
}
