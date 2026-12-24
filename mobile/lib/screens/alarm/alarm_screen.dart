import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../constants/routes.dart';
import '../../core/alarm/alarm_prefs_provider.dart';
import '../../core/alarm/alarm_providers.dart';
import '../../core/alarm/alarm_scheduler.dart';
import '../../core/timezone/device_timezone.dart';
import '../../theme/app_colors.dart';
import 'helpers/snooze_message.dart';
import 'providers/alarm_now_provider.dart';
import 'providers/alarm_provider.dart';
import 'widgets/alarm_view.dart';
import 'widgets/stray_alarm_view.dart';

const _actionError = 'Chưa tắt được chuông. Bấm lại.';
const _rearmError =
    'Đã tắt chuông nhưng chưa đặt được lần nhắc sau. '
    'Mở danh sách lịch và đặt lại.';

class AlarmScreen extends ConsumerStatefulWidget {
  const AlarmScreen({super.key, required this.reminderId});

  final String reminderId;

  @override
  ConsumerState<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends ConsumerState<AlarmScreen> {
  // Đang có tiếng chuông mà không mở được lịch của màn này
  var _stray = false;

  AlarmScheduler get _scheduler => ref.read(alarmSchedulerProvider);

  // Không hỏi được máy thì coi như còn chuông, để người dùng còn nút tắt
  Future<bool> _hasRinging() async {
    try {
      return await _scheduler.hasRinging();
    } on Object catch (error) {
      debugPrint('Không hỏi được chuông đang kêu: ${error.runtimeType}');
      return true;
    }
  }

  Future<String?> _otherRinging() async {
    try {
      final other = await _scheduler.otherRinging(widget.reminderId);
      return other?.reminderId;
    } on Object catch (error) {
      debugPrint('Không tìm được chuông khác: ${error.runtimeType}');
      return null;
    }
  }

  /// Mở chuông khác nếu đang kêu, không thì về trang chủ. Trả true khi về
  /// trang chủ.
  Future<bool> _leave() async {
    if (!mounted) return false;
    final other = await _otherRinging();
    if (!mounted) return false;
    context.go(other == null ? Routes.home : Routes.alarmFor(other));
    return other == null;
  }

  Future<void> _resolveMissing() async {
    final ringing = await _hasRinging();
    if (!mounted) return;
    if (ringing) {
      setState(() => _stray = true);
    } else {
      context.go(Routes.home);
    }
  }

  /// [action] trả câu cần báo trên màn sẽ tới, nếu có.
  Future<void> _run(Future<String?> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    void tell(String message) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    final String? message;
    try {
      message = await action();
    } on AlarmRearmException {
      tell(_rearmError);
      await _leave();
      return;
    } on Object catch (error) {
      debugPrint('Lỗi báo thức: ${error.runtimeType}');
      tell(_actionError);
      return;
    }
    // Sang chuông khác thì không báo: thông báo sẽ che hai nút của nó
    if (await _leave() && message != null) tell(message);
  }

  Future<void> _silence() => _run(() async {
    await _scheduler.silenceRinging();
    return null;
  });

  @override
  Widget build(BuildContext context) {
    final provider = alarmProvider(widget.reminderId);
    final alarm = ref.watch(provider).value;
    ref.listen(provider, (_, next) {
      final nothing =
          next is AsyncError || (next is AsyncData && next.value == null);
      if (nothing) unawaited(_resolveMissing());
    });
    final wallClock = ref.watch(wallClockProvider);
    // Chưa đọc xong cài đặt thì chưa ghi "Đang đọc"
    final readsAloud =
        ref.watch(alarmPrefsProvider).value?.style.rings ?? false;

    Future<String?> done() async {
      await ref.read(provider.notifier).done();
      return null;
    }

    Future<String?> snooze() async {
      final at = await ref.read(provider.notifier).snooze();
      return at == null ? null : snoozeMessage(wallClock.wallTimeOf(at));
    }

    return PopScope(
      // Chuông đang kêu: chỉ rời màn bằng nút trên màn
      canPop: alarm == null && !_stray,
      child: Scaffold(
        backgroundColor: AppColors.alarmBg,
        body: SafeArea(
          child: switch (alarm) {
            _ when _stray => StrayAlarmView(onSilence: _silence),
            null => Center(
              child: CircularProgressIndicator(
                color: AppColors.brand,
                semanticsLabel: 'Đang mở báo thức',
              ),
            ),
            _ => AlarmView(
              alarm: alarm,
              wall: wallClock.wallTimeOf(ref.watch(alarmNowProvider)),
              readsAloud: readsAloud,
              onDone: () => _run(done),
              onSnooze: () => _run(snooze),
            ),
          },
        ),
      ),
    );
  }
}
