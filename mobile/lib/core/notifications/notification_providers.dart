import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth_storage/auth_providers.dart';
import '../clock/clock_providers.dart';
import '../local_db/local_db_providers.dart';
import '../settings/settings_providers.dart';
import '../timezone/device_timezone.dart';
import 'local_notifier.dart';
import 'plugin_local_notifier.dart';
import 'summary_notification_scheduler.dart';

final localNotifierProvider = Provider<LocalNotifier>(
  (ref) => PluginLocalNotifier(),
);

final summaryNotificationSchedulerProvider =
    Provider<SummaryNotificationScheduler>(
      (ref) => SummaryNotificationScheduler(
        notifier: ref.watch(localNotifierProvider),
        settings: ref.watch(settingsStoreProvider),
        cache: ref.watch(reminderCacheProvider),
        clock: ref.watch(wallClockProvider),
        now: ref.watch(clockProvider),
        isAllowed: () => ref.read(authStatusProvider) != AuthStatus.signedOut,
      ),
    );
