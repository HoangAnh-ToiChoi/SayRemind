import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alarm/alarm_providers.dart';
import '../../../core/alarm/alarm_scheduler.dart';
import '../../../core/alarm/scheduled_alarm.dart';
import '../../../core/recurrence/next_occurrence.dart';
import '../../../core/reminders/complete_reminder.dart';
import '../../../core/tts/tts_providers.dart';
import '../helpers/spoken_text.dart';

/// Chuông kêu một mình chừng này rồi máy mới đọc.
const speakDelay = Duration(seconds: 3);

/// Báo thức đang kêu của một lịch; null nếu trên máy không có.
final alarmProvider = AsyncNotifierProvider.autoDispose
    .family<AlarmNotifier, ScheduledAlarm?, String>(AlarmNotifier.new);

class AlarmNotifier extends AsyncNotifier<ScheduledAlarm?> {
  AlarmNotifier(this.reminderId);

  final String reminderId;
  Timer? _speaking;

  @override
  Future<ScheduledAlarm?> build() async {
    final speaker = ref.watch(speakerProvider);
    ref.onDispose(() {
      _speaking?.cancel();
      unawaited(speaker.stop());
    });
    final prefsStore = ref.watch(alarmPrefsStoreProvider);
    final alarm = await ref
        .watch(alarmSchedulerProvider)
        .findActive(reminderId);
    if (alarm == null) return null;
    // "Chỉ rung" là máy phải im: không đọc to
    final readsAloud = (await prefsStore.read()).style.rings;
    if (readsAloud && ref.mounted) {
      _speaking = Timer(
        speakDelay,
        () => unawaited(speaker.speak(spokenText(alarm.title))),
      );
    }
    return alarm;
  }

  Future<void> done() async {
    final alarm = state.value;
    if (alarm == null) return;
    _speaking?.cancel();
    final complete = ref.read(completeReminderProvider);
    // Hết phiên vẫn đặt lần lặp kế tiếp; đăng xuất hẳn thì đã không còn chuông
    final kept = await ref.read(alarmSchedulerProvider).finish(alarm);
    // Đã bị hủy thì lịch có thể không còn là của người đang dùng máy
    if (!kept) return;
    final isRealOneTime =
        alarm.repeat == Repeat.none && alarm.reminderId != testAlarmReminderId;
    // Không chờ mạng: chuông đã tắt là rời màn được
    if (isRealOneTime) unawaited(complete(alarm.reminderId));
  }

  /// Trả giờ sẽ kêu lại.
  Future<DateTime?> snooze() async {
    final alarm = state.value;
    if (alarm == null) return null;
    _speaking?.cancel();
    return ref.read(alarmSchedulerProvider).snooze(alarm);
  }
}
