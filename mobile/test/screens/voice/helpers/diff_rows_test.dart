import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/core/recurrence/wall_clock.dart';
import 'package:sayremind/core/reminders/reminder.dart';
import 'package:sayremind/core/reminders/reminder_draft.dart';
import 'package:sayremind/screens/voice/helpers/diff_rows.dart';

void main() {
  final clock = WallClock('Asia/Ho_Chi_Minh');
  final old = Reminder(
    id: 'a',
    title: 'Đi nha sĩ',
    remindAt: DateTime.utc(2026, 12, 1, 8),
  );

  List<DiffRow> rows({
    String title = 'Đi nha sĩ',
    DateTime? at,
    Repeat repeat = Repeat.none,
    String? note,
  }) => diffRows(
    old,
    ReminderDraft(
      title: title,
      remindAt: at ?? old.remindAt,
      repeat: repeat,
      note: note,
    ),
    clock,
    DateTime.utc(2026, 11, 28),
  );

  test('chỉ đổi giờ: đủ Nội dung, Ngày, Giờ, Lặp lại; chỉ Giờ nhấn', () {
    final result = rows(at: DateTime.utc(2026, 12, 1, 9));

    expect(result.map((r) => r.label), ['Nội dung', 'Ngày', 'Giờ', 'Lặp lại']);
    expect(result.map((r) => r.changed), [false, false, true, false]);
    expect(result[2], (
      label: 'Giờ',
      before: '15:00',
      after: '16:00',
      changed: true,
    ));
  });

  test('chỉ dời ngày: vẫn thấy giờ hẹn', () {
    final result = rows(at: DateTime.utc(2026, 12, 2, 8));

    expect(result[2], (
      label: 'Giờ',
      before: '15:00',
      after: '15:00',
      changed: false,
    ));
  });

  test('đổi ngày, kiểu lặp và ghi chú', () {
    final result = rows(
      at: DateTime.utc(2026, 12, 2, 8),
      repeat: Repeat.weekly,
      note: 'Mang sổ',
    );

    expect(result.map((r) => r.label), [
      'Nội dung',
      'Ngày',
      'Giờ',
      'Lặp lại',
      'Ghi chú',
    ]);
    expect(result.last.before, emptyValue);
    expect(result.last.after, 'Mang sổ');
  });

  test('ngày luôn kèm thứ', () {
    final result = rows(at: DateTime.utc(2026, 12, 2, 8));

    expect((result[1].before, result[1].after), ('T3 01/12', 'T4 02/12'));
  });

  test('đổi tên thì dòng Nội dung được đánh dấu', () {
    final result = rows(title: 'Khám răng');

    expect(result.map((r) => r.changed), [true, false, false, false]);
    expect(result.first.after, 'Khám răng');
  });
}
