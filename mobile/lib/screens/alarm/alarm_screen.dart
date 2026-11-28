import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../constants/routes.dart';
import '../../core/timezone/device_timezone.dart';
import '../../theme/app_colors.dart';
import 'providers/alarm_provider.dart';
import 'widgets/alarm_view.dart';

const _actionError = 'Chưa tắt được chuông. Bấm lại.';

class AlarmScreen extends ConsumerWidget {
  const AlarmScreen({super.key, required this.reminderId});

  final String reminderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = alarmProvider(reminderId);
    final alarm = ref.watch(provider).value;
    // Id không khớp báo thức nào trên máy: không làm gì, về trang chủ
    ref.listen(provider, (_, next) {
      final nothing =
          next is AsyncError || (next is AsyncData && next.value == null);
      if (nothing) context.go(Routes.home);
    });

    Future<void> run(Future<void> Function() action) async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await action();
      } on Object catch (error) {
        debugPrint('Lỗi báo thức: ${error.runtimeType}');
        messenger.showSnackBar(const SnackBar(content: Text(_actionError)));
        return;
      }
      if (context.mounted) context.go(Routes.home);
    }

    return PopScope(
      // Chuông đang kêu: chỉ rời màn bằng Xong hoặc Hoãn
      canPop: alarm == null,
      child: Scaffold(
        backgroundColor: AppColors.alarmBg,
        body: SafeArea(
          child: alarm == null
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.surface,
                    semanticsLabel: 'Đang mở báo thức',
                  ),
                )
              : AlarmView(
                  alarm: alarm,
                  wall: ref.watch(wallClockProvider).wallTimeOf(alarm.at),
                  onDone: () => run(ref.read(provider.notifier).done),
                  onSnooze: () => run(ref.read(provider.notifier).snooze),
                ),
        ),
      ),
    );
  }
}
