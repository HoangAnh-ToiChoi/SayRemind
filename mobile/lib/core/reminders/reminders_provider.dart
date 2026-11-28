import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/api_exception.dart';
import '../../services/reminder_service.dart';
import '../alarm/alarm_providers.dart';
import '../auth_storage/auth_providers.dart';
import '../auth_storage/auth_storage.dart';
import '../local_db/local_db_providers.dart';
import '../local_db/reminder_cache.dart';
import '../notifications/notification_providers.dart';
import 'fetch_reminders.dart';
import 'reminder.dart';
import 'reminder_mutations.dart';
import 'reminders_state.dart';

// Tự hủy khi rời hết các màn dùng nó (ví dụ về màn đăng nhập), nên phiên sau
// không bao giờ thấy trạng thái còn sót của phiên trước
final remindersProvider =
    AsyncNotifierProvider.autoDispose<RemindersNotifier, RemindersState>(
      RemindersNotifier.new,
    );

/// Danh sách lịch: hiện bản lưu trước, hỏi server sau. Thêm / sửa / xóa cần
/// mạng; lỗi được ném [ApiException] cho nơi gọi hiển thị.
class RemindersNotifier extends AsyncNotifier<RemindersState>
    with ReminderMutations {
  Future<void>? _refreshing;
  // Tăng sau mỗi lần sửa, để danh sách tải dở không ghi đè thay đổi mới
  int _changes = 0;

  @override
  ReminderCache get cache => ref.read(reminderCacheProvider);
  @override
  ReminderService get service => ref.read(reminderServiceProvider);

  @override
  Future<RemindersState> build() async {
    _refreshing = null;
    if (ref.watch(authStatusProvider) != AuthStatus.signedIn) {
      return const RemindersState();
    }
    final cache = this.cache;
    final generation = cache.generation;
    final cached = await cache.readAll();
    if (cached.isEmpty) {
      final items = await _fetch(cache, generation);
      if (!isStale(cache, generation)) _arm(items);
      return RemindersState(items: items);
    }
    // Mở app lúc mất mạng vẫn phải có báo thức theo bản lưu
    _arm(cached);
    // Chạy sau khi trạng thái "có bản lưu" đã hiện lên
    unawaited(
      future.then((_) async {
        if (ref.mounted) await refresh();
      }),
    );
    return RemindersState(items: cached, syncing: true);
  }

  Future<void> refresh() => _refreshing ??= _sync().whenComplete(() {
    _refreshing = null;
  });

  Future<void> _sync() async {
    final cache = this.cache;
    final generation = cache.generation;
    final shown = state.value;
    state = shown == null
        ? const AsyncLoading()
        : AsyncData(RemindersState(items: shown.items, syncing: true));
    try {
      final items = await _fetch(cache, generation);
      if (isStale(cache, generation)) return;
      state = AsyncData(RemindersState(items: items));
      _arm(items);
    } on ApiException catch (error, stack) {
      if (isStale(cache, generation)) return;
      final latest = state.value;
      state = latest == null
          ? AsyncError(error, stack)
          : AsyncData(RemindersState(items: latest.items, syncError: error));
    }
  }

  Future<List<Reminder>> _fetch(ReminderCache cache, int generation) {
    final storage = ref.read(authStorageProvider);
    return fetchReminders(
      service,
      cache,
      generation,
      () => _changes,
      onAccountAlive: () => forgetDeleteAttempt(storage),
    );
  }

  void _arm(List<Reminder> items) {
    // Hết phiên thì danh sách ở đây rỗng hoặc dở dang: đồng bộ theo nó sẽ hủy
    // mất báo thức đã đặt
    if (!ref.mounted || ref.read(authStatusProvider) != AuthStatus.signedIn) {
      return;
    }
    unawaited(ref.read(summaryNotificationSchedulerProvider).reschedule());
    unawaited(
      ref.read(alarmSchedulerProvider).syncAll(items).catchError((
        Object error,
      ) {
        debugPrint('Không đồng bộ được báo thức: ${error.runtimeType}');
      }),
    );
  }

  @override
  bool isStale(ReminderCache cache, int generation) =>
      !ref.mounted || cache.generation != generation;

  /// Thay lịch [id] trên màn bằng [replacement]; null là bỏ đi.
  @override
  void show(String id, Reminder? replacement) {
    _changes++;
    final shown = state.value;
    if (shown == null) {
      unawaited(refresh());
      return;
    }
    final items = [
      for (final item in shown.items)
        if (item.id != id) item,
      ?replacement,
    ];
    state = AsyncData(
      RemindersState(
        items: items,
        syncing: shown.syncing,
        syncError: shown.syncError,
      ),
    );
    _arm(items);
  }
}
