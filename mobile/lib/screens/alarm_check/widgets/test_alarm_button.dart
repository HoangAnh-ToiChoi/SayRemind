import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alarm/alarm_providers.dart';
import '../../../theme/app_sizes.dart';

class TestAlarmButton extends ConsumerWidget {
  const TestAlarmButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> schedule() async {
      final messenger = ScaffoldMessenger.of(context);
      var message = 'Chuông sẽ kêu sau 10 giây. Thử khóa màn hình để kiểm tra.';
      try {
        await ref.read(alarmSchedulerProvider).scheduleTest();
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
          icon: const Icon(Icons.alarm_rounded),
          label: const Text('Thử kêu sau 10 giây'),
        ),
      ),
    );
  }
}
