import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alarm/alarm_providers.dart';
import '../../../theme/app_sizes.dart';
import '../helpers/test_alarm_message.dart';
import '../../../theme/app_icons.dart';

class TestAlarmButton extends ConsumerWidget {
  const TestAlarmButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> schedule() async {
      final messenger = ScaffoldMessenger.of(context);
      final prefsStore = ref.read(alarmPrefsStoreProvider);
      final scheduler = ref.read(alarmSchedulerProvider);
      String message;
      try {
        await scheduler.scheduleTest();
        message = testAlarmMessage((await prefsStore.read()).style);
      } on Object catch (error) {
        debugPrint('Không đặt được chuông thử: ${error.runtimeType}');
        message = 'Không đặt được chuông thử. Kiểm tra các mục chưa bật.';
      }
      if (!messenger.mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: FilledButton.icon(
          onPressed: schedule,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSizes.buttonHeightBottom),
          ),
          icon: const Icon(AppIcons.alarm),
          label: const Text('Thử kêu sau 10 giây'),
        ),
      ),
    );
  }
}
