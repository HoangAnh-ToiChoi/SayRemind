import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/api_exception.dart';
import '../../services/reminder_service.dart';
import '../auth_storage/auth_providers.dart';
import '../local_db/local_db_providers.dart';
import '../local_db/reminder_cache.dart';
import 'reminder.dart';
import 'reminder_draft.dart';
import 'reminders_state.dart';

// Tự hủy khi rời hết các màn dùng nó (ví dụ về màn đăng nhập), nên phiên sau
// không bao giờ thấy trạng thái còn sót của phiên trước
final remindersProvider =
    AsyncNotifierProvider.autoDispose<RemindersNotifier, RemindersState>(
      RemindersNotifier.new,
    );

/// Danh sách lịch: hiện bản lưu trước, hỏi server sau. Thêm / sửa / xóa cần
/// mạng; lỗi được ném [ApiException] cho nơi gọi hiển thị.
class RemindersNotifier extends AsyncNotifier<RemindersState> {
  Future<void>? _refreshing;
  // Tăng sau mỗi lần sửa, để danh sách tải dở không ghi đè thay đổi mới
  int _changes = 0;

  ReminderCache get _cache => ref.read(reminderCacheProvider);
  ReminderService get _service => ref.read(reminderServiceProvider);

  @override
  Future<RemindersState> build() async {
    _refreshing = null;
    if (ref.watch(authStatusProvider) == AuthStatus.signedOut) {
      return const RemindersState();
    }
    final cache = _cache;
    final generation = cache.generation;
    final cached = await cache.readAll();
    if (cached.isEmpty) {
      return RemindersState(items: await _fetch(cache, generation));
    }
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
    final cache = _cache;
    final generation = cache.generation;
    final shown = state.value;
    state = shown == null
        ? const AsyncLoading()
        : AsyncData(RemindersState(items: shown.items, syncing: true));
    try {
      final items = await _fetch(cache, generation);
      if (_isStale(cache, generation)) return;
      state = AsyncData(RemindersState(items: items));
    } on ApiException catch (error, stack) {
      if (_isStale(cache, generation)) return;
      final latest = state.value;
      state = latest == null
          ? AsyncError(error, stack)
          : AsyncData(RemindersState(items: latest.items, syncError: error));
    }
  }

  Future<List<Reminder>> _fetch(ReminderCache cache, int generation) async {
    final service = _service;
    while (true) {
      final before = _changes;
      final items = await service.list();
      if (before != _changes) continue;
      await cache.write(generation, (store) => store.replaceAll(items));
      return items;
    }
  }

  bool _isStale(ReminderCache cache, int generation) =>
      !ref.mounted || cache.generation != generation;

  Future<void> create(ReminderDraft draft) {
    final service = _service;
    return _save(() => service.create(draft));
  }

  Future<void> edit(String id, Map<String, Object?> changes) {
    final service = _service;
    return _save(() => service.update(id, changes));
  }

  Future<void> markDone(String id) {
    final service = _service;
    return _save(() => service.markDone(id));
  }

  Future<void> remove(String id) async {
    final cache = _cache;
    final generation = cache.generation;
    try {
      await _service.delete(id);
    } on ApiException catch (error) {
      // Đã bị xóa ở nơi khác thì coi như xóa xong
      if (error.code != 'REMINDER_NOT_FOUND') rethrow;
    }
    await cache.write(generation, (store) => store.delete(id));
    if (!_isStale(cache, generation)) _show(id, null);
  }

  Future<void> _save(Future<Reminder> Function() request) async {
    final cache = _cache;
    final generation = cache.generation;
    final saved = await request();
    // Lịch đã xong không còn trong danh sách
    final kept = saved.done ? null : saved;
    await cache.write(
      generation,
      (store) => kept == null ? store.delete(saved.id) : store.upsert(kept),
    );
    if (!_isStale(cache, generation)) _show(saved.id, kept);
  }

  /// Thay lịch [id] trên màn bằng [replacement]; null là bỏ đi.
  void _show(String id, Reminder? replacement) {
    _changes++;
    final shown = state.value;
    if (shown == null) {
      unawaited(refresh());
      return;
    }
    state = AsyncData(
      RemindersState(
        items: [
          for (final item in shown.items)
            if (item.id != id) item,
          ?replacement,
        ],
        syncing: shown.syncing,
        syncError: shown.syncError,
      ),
    );
  }
}
