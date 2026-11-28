import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../constants/routes.dart';
import '../../../core/clock/clock_providers.dart';
import '../../../core/format/date_labels.dart';
import '../../../core/timezone/device_timezone.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_icons.dart';

class ListHeader extends ConsumerWidget {
  const ListHeader({super.key, this.inScroll = false});

  /// Nằm trong danh sách cuộn thì lề ngang đã do danh sách lo.
  final bool inScroll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref
        .watch(wallClockProvider)
        .wallTimeOf(ref.watch(nowProvider));
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        inScroll ? 0 : AppSizes.screenPadding,
        inScroll ? AppSizes.s8 : AppSizes.s16,
        inScroll ? 0 : AppSizes.screenPadding,
        AppSizes.s8,
      ),
      child: Row(
        spacing: AppSizes.s12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headerDateLabel(today),
                  style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
                ),
                Semantics(
                  header: true,
                  child: Text('Lịch của bạn', style: text.headlineSmall),
                ),
              ],
            ),
          ),
          IconButton.outlined(
            tooltip: 'Cài đặt',
            onPressed: () => context.push(Routes.settings),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.ink,
              side: const BorderSide(color: AppColors.line),
              fixedSize: const Size.square(AppSizes.roundButton),
            ),
            icon: const Icon(AppIcons.settings),
          ),
        ],
      ),
    );
  }
}
