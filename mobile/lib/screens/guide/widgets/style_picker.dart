import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alarm/alarm_prefs.dart';
import '../../../core/alarm/alarm_prefs_labels.dart';
import '../../../core/alarm/alarm_prefs_provider.dart';
import '../../../core/alarm/run_prefs_change.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_theme.dart';
import '../constants/guide_copy.dart';
import 'guide_text.dart';

/// Ba kiểu báo bấm được ngay: đổi đúng cài đặt thật của máy.
class StylePickerCard extends ConsumerWidget {
  const StylePickerCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final prefs = ref.watch(alarmPrefsProvider);
    final selected = prefs.value?.style;

    void choose(AlarmStyle style) => runPrefsChange(
      context,
      () => ref.read(alarmPrefsProvider.notifier).setStyle(style),
    );

    return Container(
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.rPanel),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSizes.s12,
        children: [
          Text(styleCardTitle, style: text.titleSmall),
          if (prefs.hasError && !prefs.isLoading)
            StatusBanner(
              message: 'Không đọc được cài đặt báo thức',
              onAction: () => ref.invalidate(alarmPrefsProvider),
            )
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSizes.s8,
                children: [
                  for (final style in AlarmStyle.values)
                    Expanded(
                      child: _Choice(
                        label: styleLabel(style),
                        selected: style == selected,
                        // Chưa đọc xong cài đặt thì chưa cho chọn
                        onTap: selected == null ? null : () => choose(style),
                      ),
                    ),
                ],
              ),
            ),
          BoldText(
            styleCardNote,
            style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.brand : AppColors.chip,
        borderRadius: BorderRadius.circular(AppSizes.rField),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(AppSizes.s4),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: selected ? AppColors.surface : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
