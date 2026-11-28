import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../constants/routes.dart';
import '../../core/reminders/manual_entry.dart';
import '../../core/reminders/reminder.dart';
import '../../core/reminders/reminders_provider.dart';
import '../../core/widgets/status_banner.dart';
import '../../services/api_exception.dart';
import '../../theme/app_sizes.dart';
import 'widgets/reminder_form_view.dart';
import '../../theme/app_icons.dart';

/// Tạo lịch ([reminderId] null) hoặc sửa lịch.
class ReminderFormScreen extends ConsumerStatefulWidget {
  const ReminderFormScreen({super.key, this.reminderId, this.prefill});

  final String? reminderId;

  /// Câu nói đem sang khi đường giọng nói không đi tiếp được.
  final ManualEntry? prefill;

  @override
  ConsumerState<ReminderFormScreen> createState() => _ReminderFormScreenState();
}

class _ReminderFormScreenState extends ConsumerState<ReminderFormScreen> {
  // Giữ bản lúc mở: danh sách đồng bộ lại không được xóa dữ liệu đang nhập,
  // và xóa xong không chớp qua trạng thái "không tìm thấy"
  Reminder? _original;
  late final ManualEntry? _prefill = widget.prefill;

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.home);
    }
  }

  // maybePop để PopScope chặn được nút này khi đang lưu
  Future<void> _back() async {
    if (!await Navigator.maybePop(context) && mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    // Theo dõi cả khi tạo mới để danh sách còn sống mà nhận lịch vừa lưu
    final reminders = ref.watch(remindersProvider);
    final id = widget.reminderId;
    if (id != null) _original ??= reminders.value?.find(id);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Quay lại',
          onPressed: _back,
          icon: const Icon(AppIcons.back),
        ),
        title: Text(id == null ? 'Thêm lịch' : 'Sửa lịch'),
      ),
      body: id == null || _original != null
          ? ReminderFormView(
              seed: (original: _original, initial: null, entry: _prefill),
              onFinished: _close,
            )
          : _waiting(reminders),
    );
  }

  Widget _waiting(AsyncValue<Object?> reminders) {
    if (reminders.hasValue) {
      return _message(
        const Text('Không tìm thấy lịch này. Có thể nó đã bị xóa hoặc xong.'),
      );
    }
    if (reminders.isLoading) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Đang tải'),
      );
    }
    final error = reminders.error;
    return _message(
      StatusBanner(
        title: 'Không tải được lịch',
        message: error is ApiException ? error.message : 'Có lỗi xảy ra.',
        onAction: () => ref.read(remindersProvider.notifier).refresh(),
      ),
    );
  }

  Widget _message(Widget child) => Padding(
    padding: const EdgeInsets.all(AppSizes.screenPadding),
    child: Center(child: child),
  );
}
