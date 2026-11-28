import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alarm/schedule_test_alarm.dart';
import '../../../theme/app_icons.dart';
import '../../../theme/app_sizes.dart';

class TestAlarmButton extends ConsumerWidget {
  const TestAlarmButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: FilledButton.icon(
          onPressed: () => scheduleTestAlarm(context, ref),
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
