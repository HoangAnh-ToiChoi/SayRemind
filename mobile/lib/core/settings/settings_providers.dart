import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/api_exception.dart';
import '../../services/settings_service.dart';
import '../auth_storage/auth_providers.dart';
import '../local_db/local_db_providers.dart';
import '../notifications/notification_providers.dart';
import '../timezone/device_timezone.dart';
import 'settings_store.dart';
import 'settings_sync.dart';

export 'settings_sync.dart';

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => const SecureSettingsStore(),
);

final settingsSyncProvider = Provider<SettingsSync>((ref) {
  final cache = ref.watch(reminderCacheProvider);
  return SettingsSync(
    service: ref.watch(settingsServiceProvider),
    store: ref.watch(settingsStoreProvider),
    timezone: ref.watch(timezoneProvider),
    // Bản lưu đổi thế hệ mỗi lần xóa dữ liệu của người dùng
    session: () => cache.generation,
    onApplied: () =>
        ref.read(summaryNotificationSchedulerProvider).reschedule(),
  );
});

/// App theo dõi provider này: mỗi lần vào phiên thì tải cài đặt, gửi múi giờ
/// máy lên server và đặt thông báo tóm tắt. Chưa gửi được thì thử lại khi
/// người dùng quay lại app.
final settingsBootstrapProvider = Provider<void>((ref) {
  var inSync = false;

  bool signedIn() =>
      ref.mounted && ref.read(authStatusProvider) == AuthStatus.signedIn;

  Future<void> sync() async {
    if (!signedIn()) return;
    final device = ref.read(timezoneProvider);
    try {
      final settings = await ref.read(settingsSyncProvider).load();
      inSync = settings.timezone == device;
    } on ApiException catch (error) {
      debugPrint('Không tải được cài đặt: ${error.code}');
    }
  }

  ref.listen(authStatusProvider, (_, _) {
    inSync = false;
    unawaited(sync());
  });
  scheduleMicrotask(sync);

  final lifecycle = AppLifecycleListener(
    onResume: () {
      if (!signedIn()) return;
      if (!inSync) unawaited(sync());
      // Thông báo chỉ đặt trước một số ngày: mở lại app thì đặt tiếp
      unawaited(ref.read(summaryNotificationSchedulerProvider).reschedule());
    },
  );
  ref.onDispose(lifecycle.dispose);
});
