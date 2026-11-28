import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../constants/routes.dart';
import '../../../core/widgets/privacy_dialog.dart';
import '../helpers/summary_row_value.dart';
import '../providers/settings_provider.dart';
import 'settings_group.dart';
import 'summary_settings_dialog.dart';

/// Tóm tắt buổi sáng, xem lại hướng dẫn và quyền riêng tư.
class OtherSection extends ConsumerWidget {
  const OtherSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    // Chỉ dòng này cần server: lỗi mạng vẫn dùng được các mục khác
    final failed = settings.hasError && !settings.isLoading;
    return SettingsGroup(
      children: [
        SettingsRow(
          label: 'Tóm tắt buổi sáng',
          value: summaryRowValue(settings.value?.settings, failed: failed),
          warning: failed,
          onTap: () => showSummarySettings(context),
        ),
        SettingsRow(
          label: 'Xem lại hướng dẫn',
          onTap: () => context.push(Routes.guide),
        ),
        SettingsRow(
          label: 'Chính sách quyền riêng tư',
          onTap: () => showPrivacyDialog(context),
        ),
      ],
    );
  }
}
