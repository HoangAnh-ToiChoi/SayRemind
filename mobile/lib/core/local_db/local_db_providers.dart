import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'reminder_cache.dart';
import 'reminder_store.dart';
import 'sqflite_reminder_store.dart';

final reminderStoreProvider = Provider<ReminderStore>(
  (ref) => SqfliteReminderStore(),
);

final reminderCacheProvider = Provider<ReminderCache>(
  (ref) => ReminderCache(ref.watch(reminderStoreProvider)),
);
