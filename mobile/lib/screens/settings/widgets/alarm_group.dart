import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alarm/schedule_test_alarm.dart';
import 'alarm_prefs_section.dart';
import 'settings_group.dart';
import 'voice_row.dart';

/// Chuông, kiểu báo, giọng đọc và nút thử kêu.
class AlarmGroup extends ConsumerWidget {
  const AlarmGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsGroup(
      children: [
        const AlarmPrefsSection(),
        const VoiceRow(),
        // Thử kêu vẫn dùng được khi không đọc được cài đặt
        SettingsRow(
          label: 'Thử kêu sau 10 giây',
          onTap: () => scheduleTestAlarm(context, ref),
        ),
      ],
    );
  }
}
