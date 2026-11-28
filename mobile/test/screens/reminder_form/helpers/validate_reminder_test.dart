import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/core/reminders/reminder.dart';
import 'package:sayremind/core/reminders/reminder_draft.dart';
import 'package:sayremind/screens/reminder_form/helpers/validate_reminder.dart';

import '../../../helpers/fake_reminder_service.dart';

void main() {
  final past = testNow.subtract(const Duration(hours: 1));

  ReminderErrors validate(
    DateTime at, {
    String title = 'Họp',
    Repeat repeat = Repeat.none,
    Reminder? original,
  }) => validateReminder(
    ReminderDraft(title: title, remindAt: at, repeat: repeat),
    now: testNow,
    original: original,
  );

  test('tiêu đề trống', () {
    final errors = validate(testNow.add(const Duration(hours: 1)), title: '  ');

    expect(errors.title, emptyTitleError);
    expect(errors.time, isNull);
  });

  test('lịch một lần: quá khứ hoặc đúng lúc này đều bị chặn', () {
    expect(validate(past).time, pastTimeError);
    expect(validate(testNow).time, pastTimeError);
  });

  test('lịch lặp được bắt đầu từ quá khứ', () {
    expect(validate(past, repeat: Repeat.daily).time, isNull);
  });

  test('sửa nội dung lịch đã lỡ thì cho qua', () {
    final missed = reminderAt('lo', const Duration(hours: -1));

    expect(validate(past, original: missed).time, isNull);
  });

  test('đổi sang giờ quá khứ khác hoặc bỏ lặp thì chặn', () {
    final missed = reminderAt('lo', const Duration(hours: -1));
    final daily = reminderAt(
      'ngay',
      const Duration(hours: -1),
      repeat: Repeat.daily,
    );
    final earlier = past.subtract(const Duration(hours: 1));

    expect(validate(earlier, original: missed).time, pastTimeError);
    expect(validate(past, original: daily).time, pastTimeError);
  });
}
