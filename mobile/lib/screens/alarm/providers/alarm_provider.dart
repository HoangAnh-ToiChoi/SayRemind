import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alarm/alarm_providers.dart';
import '../../../core/alarm/alarm_scheduler.dart';
import '../../../core/alarm/scheduled_alarm.dart';
import '../../../core/auth_storage/auth_providers.dart';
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
    final alarm = await ref
        .watch(alarmSchedulerProvider)
        .findActive(reminderId);
    if (alarm != null && ref.mounted) {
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
    // Hết phiên thì chỉ tắt chuông, không gọi server
    final signedIn = ref.read(authStatusProvider) == AuthStatus.signedIn;
    final complete = ref.read(completeReminderProvider);
    await ref.read(alarmSchedulerProvider).finish(alarm, rearm: signedIn);
    final isRealOneTime =
        alarm.repeat == Repeat.none && alarm.reminderId != testAlarmReminderId;
    // Không chờ mạng: chuông đã tắt là rời màn được
    if (signedIn && isRealOneTime) unawaited(complete(alarm.reminderId));
  }

  Future<void> snooze() async {
    final alarm = state.value;
    if (alarm == null) return;
    _speaking?.cancel();
    await ref.read(alarmSchedulerProvider).snooze(alarm);
  }
}
