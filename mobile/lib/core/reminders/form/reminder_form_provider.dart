import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/api_exception.dart';
import '../../clock/clock_providers.dart';
import '../../recurrence/next_occurrence.dart';
import '../../recurrence/wall_clock.dart';
import '../../timezone/device_timezone.dart';
import '../reminder.dart';
import '../reminder_draft.dart';
import '../reminders_provider.dart';
import 'form_seed.dart';
import 'reminder_form_state.dart';
import 'validate_reminder.dart';

/// Nơi gọi giữ nguyên các đối tượng trong [FormSeed] suốt đời màn để dữ liệu
/// đang nhập không bị đặt lại.
final reminderFormProvider = NotifierProvider.autoDispose
    .family<ReminderFormNotifier, ReminderFormState, FormSeed>(
      ReminderFormNotifier.new,
    );

class ReminderFormNotifier extends Notifier<ReminderFormState> {
  ReminderFormNotifier(this.seed);

  final FormSeed seed;

  Reminder? get original => seed.original;

  late WallClock _clock;
  // Mốc và giờ lúc mở form: chưa đổi thì giữ đúng mốc cũ, không quy đổi lại
  DateTime? _anchor;
  late DateTime _initialWall;

  @override
  ReminderFormState build() {
    _clock = ref.watch(wallClockProvider);
    final anchor = _anchor = seed.initial?.remindAt ?? original?.remindAt;
    _initialWall = anchor == null ? _nextFullHour() : _clock.wallTimeOf(anchor);
    final source = openingDraft(seed, _initialWall);
    return ReminderFormState(
      title: source.title,
      note: source.note ?? '',
      wall: _initialWall,
      repeat: source.repeat,
    );
  }

  DateTime _nextFullHour() {
    final now = _clock.wallTimeOf(ref.read(clockProvider)());
    return DateTime.utc(now.year, now.month, now.day, now.hour + 1);
  }

  void setTitle(String title) => state = state.copyWith(title: title);

  void setNote(String note) => state = state.copyWith(note: note);

  void setRepeat(Repeat repeat) => state = state.copyWith(repeat: repeat);

  void setDate(DateTime date) => state = state.copyWith(
    wall: DateTime.utc(
      date.year,
      date.month,
      date.day,
      state.wall.hour,
      state.wall.minute,
    ),
  );

  void setTime(int hour, int minute) => state = state.copyWith(
    wall: DateTime.utc(
      state.wall.year,
      state.wall.month,
      state.wall.day,
      hour,
      minute,
    ),
  );

  /// Lịch theo đúng những gì đang nhập.
  ReminderDraft get draft {
    final anchor = _anchor;
    final unchanged = anchor != null && state.wall == _initialWall;
    final note = state.note.trim();
    return ReminderDraft(
      title: state.title.trim(),
      note: note.isEmpty ? null : note,
      remindAt: unchanged ? anchor : _clock.toUtc(state.wall),
      repeat: state.repeat,
    );
  }

  ReminderErrors check(DateTime now) =>
      validateReminder(draft, now: now, original: original);

  /// Trả true khi đã lưu xong và có thể đóng form.
  Future<bool> save() async {
    if (state.busy != null) return false;
    final draft = this.draft;
    final errors = check(ref.read(clockProvider)());
    if (errors.title != null || errors.time != null) {
      state = state.copyWith(titleError: errors.title, timeError: errors.time);
      return false;
    }
    final reminders = ref.read(remindersProvider.notifier);
    final existing = original;
    if (existing == null) {
      return _send(FormAction.save, () => reminders.create(draft));
    }
    final changes = draft.changesFrom(existing);
    if (changes.isEmpty) return true;
    return _send(FormAction.save, () => reminders.edit(existing.id, changes));
  }

  /// Gọi sau khi người dùng đã xác nhận xóa.
  Future<bool> delete() async {
    final existing = original;
    if (existing == null || state.busy != null) return false;
    final reminders = ref.read(remindersProvider.notifier);
    return _send(FormAction.delete, () => reminders.remove(existing.id));
  }

  Future<bool> _send(FormAction action, Future<void> Function() request) async {
    state = state.copyWith(busy: action);
    try {
      await request();
      return ref.mounted;
    } on ApiException catch (error) {
      if (!ref.mounted) return false;
      state = error.code == 'REMINDER_IN_PAST'
          ? state.copyWith(timeError: pastTimeError)
          : state.copyWith(submitError: error.message, failed: action);
      return false;
    }
  }
}
