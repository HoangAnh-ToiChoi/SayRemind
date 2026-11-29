// Các lệnh sửa dữ liệu của danh sách lịch, tách khỏi phần tải và đồng bộ.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/api_exception.dart';
import '../../services/reminder_service.dart';
import '../local_db/reminder_cache.dart';
import 'pending_done.dart';
import 'reminder.dart';
import 'reminder_draft.dart';
import 'reminders_state.dart';

mixin ReminderMutations on AsyncNotifier<RemindersState> {
  ReminderCache get cache;
  ReminderService get service;

  bool isStale(ReminderCache cache, int generation);

  /// Bỏ các lịch [ids] khỏi màn rồi thêm [added].
  void replace(Set<String> ids, List<Reminder> added);

  /// Thay lịch [id] trên màn bằng [replacement]; null là bỏ đi.
  void show(String id, Reminder? replacement) => replace({id}, [?replacement]);

  Future<void> create(ReminderDraft draft) {
    final service = this.service;
    return _save(() => service.create(draft));
  }

  Future<void> createMany(List<ReminderDraft> drafts) async {
    final service = this.service;
    final cache = this.cache;
    final generation = cache.generation;
    final saved = await service.createMany(drafts);
    await cache.write(generation, (store) async {
      for (final item in saved) {
        await store.upsert(item);
      }
    });
    if (isStale(cache, generation)) return;
    replace({for (final item in saved) item.id}, saved);
  }

  Future<void> edit(String id, Map<String, Object?> changes) {
    final service = this.service;
    return _save(() => service.update(id, changes));
  }

  /// Lỗi tạm thời vẫn tính là xong: xếp hàng chờ rồi gửi lại sau.
  Future<void> markDone(String id) async {
    final service = this.service;
    final cache = this.cache;
    final generation = cache.generation;
    try {
      await _save(() => service.markDone(id));
    } on ApiException catch (error) {
      if (!error.isTemporary) rethrow;
      await queueDone(cache, generation, id);
      if (!isStale(cache, generation)) show(id, null);
    }
  }

  Future<void> remove(String id) async {
    final cache = this.cache;
    final generation = cache.generation;
    try {
      await service.delete(id);
    } on ApiException catch (error) {
      // Đã bị xóa ở nơi khác thì coi như xóa xong
      if (error.code != 'REMINDER_NOT_FOUND') rethrow;
    }
    await cache.write(generation, (store) => store.delete(id));
    if (!isStale(cache, generation)) show(id, null);
  }

  Future<void> _save(Future<Reminder> Function() request) async {
    final cache = this.cache;
    final generation = cache.generation;
    final saved = await request();
    // Lịch đã xong không còn trong danh sách
    final kept = saved.done ? null : saved;
    await cache.write(
      generation,
      (store) => kept == null ? store.delete(saved.id) : store.upsert(kept),
    );
    if (!isStale(cache, generation)) show(saved.id, kept);
  }
}
