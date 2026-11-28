import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/reminders/reminders_provider.dart';
import '../../core/reminders/reminders_state.dart';
import '../../core/widgets/status_banner.dart';
import '../../services/api_exception.dart';
import '../../theme/app_sizes.dart';
import 'widgets/bottom_actions.dart';
import 'widgets/empty_reminders.dart';
import 'widgets/list_header.dart';
import 'widgets/reminder_list.dart';
import '../../core/widgets/skeleton_card.dart';
import '../../theme/app_icons.dart';

const _errorTitle = 'Không tải được lịch mới';

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminders = ref.watch(remindersProvider);
    Future<void> refresh() => ref.read(remindersProvider.notifier).refresh();
    final data = reminders.value;
    // Máy nằm ngang: đầu trang cuộn đi để danh sách còn chỗ
    final header =
        MediaQuery.sizeOf(context).height < AppSizes.shortScreenHeight
        ? const ListHeader(inScroll: true)
        : null;

    return Scaffold(
      bottomNavigationBar: const BottomActions(),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (header == null) const ListHeader(),
            // Máy chủ có thể đang thức dậy: báo nhỏ, không chặn màn
            if (data != null && data.syncing)
              const LinearProgressIndicator(semanticsLabel: 'Đang cập nhật'),
            Expanded(
              child: RefreshIndicator(
                onRefresh: refresh,
                child: switch (reminders) {
                  _ when data != null => _content(data, refresh, header),
                  AsyncValue(isLoading: true) => _scroll([
                    ?header,
                    const SkeletonList(),
                  ]),
                  AsyncValue(:final error) => _scroll([
                    ?header,
                    StatusBanner(
                      title: _errorTitle,
                      message: error is ApiException
                          ? error.message
                          : 'Có lỗi xảy ra.',
                      icon: AppIcons.offline,
                      onAction: refresh,
                    ),
                  ]),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(RemindersState state, VoidCallback onRetry, Widget? header) {
    final banner = state.syncError == null
        ? null
        : StatusBanner(
            title: _errorTitle,
            message: 'Đang hiện bản lưu trên máy. Báo thức vẫn kêu đúng giờ.',
            icon: AppIcons.offline,
            onAction: onRetry,
          );
    if (state.items.isNotEmpty) {
      return _scroll([?header, ?banner, ReminderList(reminders: state.items)]);
    }
    // Rỗng: giữa màn, vẫn kéo xuống làm mới được
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: Column(
              spacing: AppSizes.s16,
              children: [
                ?header,
                ?banner,
                const Expanded(child: Center(child: EmptyReminders())),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _scroll(List<Widget> children) => ListView.separated(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(
      AppSizes.screenPadding,
      AppSizes.s8,
      AppSizes.screenPadding,
      AppSizes.s24,
    ),
    itemCount: children.length,
    separatorBuilder: (_, _) => const SizedBox(height: AppSizes.s8),
    itemBuilder: (_, index) => children[index],
  );
}
