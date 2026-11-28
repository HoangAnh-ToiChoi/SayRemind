import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../constants/routes.dart';
import '../../core/clock/clock_providers.dart';
import '../../core/timezone/device_timezone.dart';
import '../../core/widgets/home_back_button.dart';
import '../../core/widgets/mic_button.dart';
import '../../core/widgets/skeleton_card.dart';
import '../../core/widgets/slide_in.dart';
import '../../core/widgets/status_banner.dart';
import '../../services/api_exception.dart';
import '../../theme/app_sizes.dart';
import 'providers/summary_provider.dart';
import 'widgets/summary_content.dart';

class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(summaryProvider);
    final today = ref
        .watch(wallClockProvider)
        .wallTimeOf(ref.watch(nowProvider));
    SummaryNotifier notifier() => ref.read(summaryProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        leading: homeBackButton(context),
        title: const Text('Tóm tắt buổi sáng'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.screenPadding,
            vertical: AppSizes.s8,
          ),
          child: MicButton(
            onPressed: () {
              notifier().silence();
              context.push(Routes.voice);
            },
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        children: [
          switch (summary) {
            AsyncValue(isLoading: true) => const SkeletonList(),
            AsyncValue(:final value?) => SlideIn(
              child: SummaryContent(
                summary: value,
                today: today,
                onReplay: () => notifier().replay(),
                onRetry: () => notifier().retry(),
              ),
            ),
            AsyncValue(:final error) => StatusBanner(
              title: 'Chưa tải được tóm tắt',
              message: error is ApiException ? error.message : 'Có lỗi xảy ra.',
              onAction: () => notifier().retry(),
            ),
          },
        ],
      ),
    );
  }
}
