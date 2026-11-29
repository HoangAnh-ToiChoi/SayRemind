import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'app.dart';
import 'core/auth_storage/auth_providers.dart';
import 'core/auth_storage/secure_auth_storage.dart';
import 'core/color_choice/color_choice_provider.dart';
import 'core/color_choice/color_choice_store.dart';
import 'core/timezone/device_timezone.dart';
import 'services/api_base_url.dart';
import 'services/api_client.dart';

Future<void> main() async {
  ensureSecureBaseUrl(apiBaseUrl, isRelease: kReleaseMode);
  // Bản release chỉ giữ icon thật sự dùng, không kèm cả bộ font
  LucideIcons.forceCompileTimeTreeShaking();
  WidgetsFlutterBinding.ensureInitialized();
  const storage = SecureAuthStorage();
  final status = await readInitialAuthStatus(storage);
  final timezone = await readDeviceTimezone();
  final color = await const SecureColorChoiceStore().read();

  runApp(
    ProviderScope(
      // Riverpod 3 mặc định tự thử lại provider lỗi; màn hình phải hiện lỗi
      // ngay và để người dùng bấm "Thử lại"
      retry: (retryCount, error) => null,
      overrides: [
        authStorageProvider.overrideWithValue(storage),
        initialAuthStatusProvider.overrideWithValue(status),
        timezoneProvider.overrideWithValue(timezone),
        initialColorChoiceProvider.overrideWithValue(color),
      ],
      child: const SayRemindApp(),
    ),
  );
}
