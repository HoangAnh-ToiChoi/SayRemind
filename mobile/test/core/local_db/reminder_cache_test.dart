import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/local_db/reminder_cache.dart';

import '../../../preview/memory_reminder_store.dart';
import '../../helpers/fake_reminder_service.dart';

class _BrokenClearStore extends MemoryReminderStore {
  _BrokenClearStore(super.initial);

  bool broken = true;

  @override
  Future<void> clear() async {
    if (broken) throw PlatformException(code: 'db');
    await super.clear();
  }
}

void main() {
  final old = reminderAt('cu', const Duration(hours: 1));

  test('ghi bằng thế hệ cũ (trước khi xóa) bị bỏ', () async {
    final cache = ReminderCache(MemoryReminderStore([old]));
    final before = cache.generation;

    await cache.clear();
    await cache.write(before, (store) => store.upsert(old));

    expect(await cache.readAll(), isEmpty);
  });

  test('xóa hỏng thì không đọc ra dữ liệu cũ, lần sau xóa lại', () async {
    final store = _BrokenClearStore([old]);
    final cache = ReminderCache(store);

    await cache.clear();
    expect(await cache.readAll(), isEmpty);

    store.broken = false;
    expect(await cache.readAll(), isEmpty);
    expect(await store.readAll(), isEmpty);
  });
}
