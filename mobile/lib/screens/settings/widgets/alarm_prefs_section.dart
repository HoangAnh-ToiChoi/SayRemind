import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alarm/alarm_prefs.dart';
import '../../../core/alarm/alarm_prefs_provider.dart';
import '../../../core/widgets/skeleton_card.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../theme/app_colors.dart';
import '../helpers/alarm_prefs_labels.dart';
import 'alarm_style_dialog.dart';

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
      AsyncValue(:final value?) => _Tiles(value),
      _ => StatusBanner(
        title: 'Không đọc được cài đặt báo thức',
        message: 'Có lỗi xảy ra.',
        onAction: () => ref.invalidate(alarmPrefsProvider),
      ),
    };
  }
}

class _Tiles extends ConsumerWidget {
  const _Tiles(this.prefs);

  final AlarmPrefs prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    AlarmPrefsNotifier notifier() => ref.read(alarmPrefsProvider.notifier);

    Future<void> run(Future<AlarmPrefsChange> Function() change) async {
      final messenger = ScaffoldMessenger.of(context);
      final message = prefsChangeMessage(await change());
      if (message == null || !messenger.mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    Future<void> chooseStyle() async {
      final style = await showDialog<AlarmStyle>(
        context: context,
        builder: (_) => AlarmStyleDialog(selected: prefs.style),
      );
      if (style == null || !context.mounted) return;
      await run(() => notifier().setStyle(style));
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            onTap: () => run(notifier().chooseSound),
            leading: const Icon(
              Icons.music_note_rounded,
              color: AppColors.brand,
            ),
            title: const Text('Chuông báo thức'),
            subtitle: Text(soundLabel(prefs)),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
          const Divider(height: 1),
          ListTile(
            onTap: chooseStyle,
            leading: const Icon(
              Icons.vibration_rounded,
              color: AppColors.brand,
            ),
            title: const Text('Kiểu báo'),
            subtitle: Text(styleLabel(prefs.style)),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}
