import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alarm/alarm_prefs.dart';
import '../../../core/alarm/alarm_prefs_labels.dart';
import '../../../core/alarm/alarm_prefs_provider.dart';
import '../../../core/alarm/run_prefs_change.dart';
import '../../../core/widgets/skeleton_card.dart';
import '../../../core/widgets/slide_in.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../theme/app_sizes.dart';
import 'alarm_style_dialog.dart';
import 'settings_group.dart';

/// Chuông báo thức và kiểu báo của máy này. Luôn có giá trị mặc định nên không
/// có trạng thái rỗng.
class AlarmPrefsSection extends ConsumerWidget {
  const AlarmPrefsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(alarmPrefsProvider)) {
      AsyncValue(isLoading: true) => Semantics(
        label: 'Đang tải',
        child: const SkeletonCard(),
      ),
      AsyncValue(:final value?) => _Rows(value),
      _ => Padding(
        padding: const EdgeInsets.all(AppSizes.s12),
        child: StatusBanner(
          title: 'Không đọc được cài đặt báo thức',
          message: 'Có lỗi xảy ra.',
          onAction: () => ref.invalidate(alarmPrefsProvider),
        ),
      ),
    };
  }
}

class _Rows extends ConsumerWidget {
  const _Rows(this.prefs);

  final AlarmPrefs prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    AlarmPrefsNotifier notifier() => ref.read(alarmPrefsProvider.notifier);

    Future<void> chooseStyle() async {
      final style = await showDialog<AlarmStyle>(
        context: context,
        builder: (_) => SlideIn(child: AlarmStyleDialog(selected: prefs.style)),
      );
      if (style == null || !context.mounted) return;
      await runPrefsChange(context, () => notifier().setStyle(style));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsRow(
          label: 'Chuông báo thức',
          value: soundLabel(prefs),
          onTap: () => runPrefsChange(context, notifier().chooseSound),
        ),
        SettingsRow(
          label: 'Kiểu báo',
          value: styleLabel(prefs.style),
          onTap: chooseStyle,
        ),
      ],
    );
  }
}
