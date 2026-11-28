import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/user_settings.dart';
import '../../../core/widgets/date_time_fields.dart';
import '../../../core/widgets/skeleton_card.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../services/api_exception.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../providers/settings_provider.dart';

/// Bật tắt và giờ của tóm tắt buổi sáng. Cài đặt luôn có sẵn ở server nên
/// không có trạng thái rỗng.
class SummarySettingsSection extends ConsumerWidget {
  const SummarySettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    SettingsNotifier notifier() => ref.read(settingsProvider.notifier);

    return switch (settings) {
      AsyncValue(isLoading: true) => Semantics(
        label: 'Đang tải',
        child: const Column(
          spacing: AppSizes.s8,
          children: [SkeletonCard(), SkeletonCard(titleWidth: 0.5)],
        ),
      ),
      AsyncValue(:final value?) => _Data(value, notifier()),
      AsyncValue(:final error) => StatusBanner(
        title: 'Không tải được cài đặt',
        message: error is ApiException ? error.message : 'Có lỗi xảy ra.',
        onAction: () => notifier().reload(),
      ),
    };
  }
}

class _Data extends StatelessWidget {
  const _Data(this.state, this.notifier);

  final SettingsState state;
  final SettingsNotifier notifier;

  Future<void> _pickTime(BuildContext context) async {
    final settings = state.settings;
    final picked = await pickTime24(
      context,
      settings.summaryHour,
      settings.summaryMinute,
    );
    if (picked == null) return;
    await notifier.change({
      'summary_time': UserSettings.timeText(picked.hour, picked.minute),
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = state.settings;
    final failed = state.failed;
    final enabled = settings.summaryEnabled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.s8,
      children: [
        if (failed != null)
          StatusBanner(
            title: 'Chưa lưu được',
            message: failed.error.message,
            onAction: () => notifier.change(failed.changes),
          ),
        Card(
          clipBehavior: Clip.antiAlias,
          color: AppColors.background,
          child: Column(
            children: [
              SwitchListTile(
                value: enabled,
                onChanged: state.saving
                    ? null
                    : (value) => notifier.change({'summary_enabled': value}),
                title: const Text('Nhắc tóm tắt mỗi sáng'),
                subtitle: const Text('Thông báo danh sách việc trong ngày'),
              ),
              const Divider(height: 1),
              ListTile(
                enabled: enabled && !state.saving,
                onTap: () => _pickTime(context),
                title: const Text('Giờ nhắc'),
                trailing: Text(
                  settings.summaryTime,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (state.saving)
                const LinearProgressIndicator(semanticsLabel: 'Đang lưu'),
            ],
          ),
        ),
      ],
    );
  }
}
