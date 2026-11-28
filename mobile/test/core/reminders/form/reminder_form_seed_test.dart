import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/reminders/form/form_seed.dart';
import 'package:sayremind/core/reminders/form/reminder_form_provider.dart';
import 'package:sayremind/core/reminders/form/validate_reminder.dart';
import 'package:sayremind/core/reminders/manual_entry.dart';
import 'package:sayremind/core/reminders/reminder_draft.dart';
import 'package:sayremind/core/reminders/reminders_provider.dart';

import '../../../helpers/fake_reminder_service.dart';
import '../../../helpers/pump_app.dart';

void main() {
  final saved = reminderAt('a', const Duration(days: 1), title: 'Đi nha sĩ');
  late FakeReminderService service;

  setUp(() => service = FakeReminderService([saved]));

  Future<ReminderFormNotifier> open(FormSeed seed) async {
    final container = testContainer(service: service);
    container.listen(remindersProvider, (_, _) {});
    await container.read(remindersProvider.future);
    final provider = reminderFormProvider(seed);
    container.listen(provider, (_, _) {});
    return container.read(provider.notifier);
  }

  FormSeed seed({
    bool update = false,
    ReminderDraft? initial,
    String text = '',
  }) => (
    original: update ? saved : null,
    initial: initial,
    entry: ManualEntry(text: text),
  );

  test('câu nói ngắn điền vào ô nội dung', () async {
    final form = await open(seed(text: 'mai gọi mẹ'));

    expect(form.draft.title, 'mai gọi mẹ');
    expect(form.draft.note, isNull);
  });

  test('câu dài hơn ô nội dung: cắt tiêu đề, giữ cả câu ở ghi chú', () async {
    final text = 'a' * 200;

    final form = await open(seed(text: text));

    expect(form.draft.title, 'a' * titleMaxLength);
    expect(form.draft.note, text);
  });

  test('đề xuất tạo: không đổi giờ thì lưu đúng mốc AI đưa', () async {
    final at = testNow.add(const Duration(days: 1, seconds: 30));
    final form = await open(
      seed(
        initial: ReminderDraft(title: 'Họp', remindAt: at),
      ),
    );

    expect(await form.save(), isTrue);

    expect(service.created.single.remindAt, at);
  });

  test('đề xuất sửa: chỉ gửi trường đã đổi', () async {
    final at = testNow.add(const Duration(days: 2));
    final form = await open(
      seed(
        update: true,
        initial: ReminderDraft(title: 'Đi nha sĩ', remindAt: at),
      ),
    );

    expect(await form.save(), isTrue);

    expect(service.changes.single, {'remind_at': at.toIso8601String()});
  });

  test('giờ đề xuất đã qua: check báo lỗi và không lưu được', () async {
    final past = testNow.subtract(const Duration(hours: 1));
    final form = await open(
      seed(
        initial: ReminderDraft(title: 'Họp', remindAt: past),
      ),
    );

    expect(form.check(testNow).time, pastTimeError);
    expect(await form.save(), isFalse);
    expect(service.created, isEmpty);

    form.setDate(DateTime.utc(2026, 12, 1));
    expect(form.check(testNow).time, isNull);
    expect(await form.save(), isTrue);
  });

  test('bấm lưu hai lần chỉ gửi một lần', () async {
    final gate = Completer<void>();
    final form = await open(seed(text: 'Gọi mẹ'));
    service.gate = gate.future;

    final first = form.save();
    final second = form.save();
    gate.complete();

    expect(await second, isFalse);
    expect(await first, isTrue);
    expect(service.created, hasLength(1));
    expect(await form.save(), isFalse, reason: 'đã lưu rồi');
  });
}
