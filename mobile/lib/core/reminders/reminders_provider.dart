import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/api_exception.dart';
import '../../services/reminder_service.dart';
import '../alarm/alarm_providers.dart';
import '../auth_storage/auth_providers.dart';
import '../local_db/local_db_providers.dart';
import '../local_db/reminder_cache.dart';
import 'pending_done.dart';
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
      final items = await _fetch(cache, generation);
      if (!_isStale(cache, generation)) _arm(items);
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
      _arm(items);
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
    await sendPendingDone(service, cache, generation);
    while (true) {
      final before = _changes;
      final listed = await service.list();
      if (before != _changes) continue;
      // Lịch còn trong hàng chờ thì người dùng đã bấm Xong rồi
      final pending = (await cache.pendingDone()).toSet();
      final items = [
        for (final item in listed)
          if (!pending.contains(item.id)) item,
      ];
      await cache.write(generation, (store) => store.replaceAll(items));
      return items;
    }
  }

  void _arm(List<Reminder> items) {
    if (!ref.mounted) return;
    unawaited(
      ref.read(alarmSchedulerProvider).syncAll(items).catchError((
        Object error,
      ) {
        debugPrint('Không đồng bộ được báo thức: ${error.runtimeType}');
      }),
    );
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

  /// Mất mạng vẫn tính là xong: xếp hàng chờ rồi gửi lại sau.
  Future<void> markDone(String id) async {
    final service = _service;
    final cache = _cache;
    final generation = cache.generation;
    try {
      await _save(() => service.markDone(id));
    } on ApiException catch (error) {
      if (!error.isNetwork) rethrow;
      await cache.write(generation, (store) async {
        await store.addPendingDone(id);
        await store.delete(id);
      });
      if (!_isStale(cache, generation)) _show(id, null);
    }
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
