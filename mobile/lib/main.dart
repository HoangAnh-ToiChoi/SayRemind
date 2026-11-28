import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/auth_storage/auth_providers.dart';
import 'core/auth_storage/secure_auth_storage.dart';
import 'services/api_base_url.dart';
import 'services/api_client.dart';

Future<void> main() async {
  ensureSecureBaseUrl(apiBaseUrl, isRelease: kReleaseMode);
  WidgetsFlutterBinding.ensureInitialized();
  const storage = SecureAuthStorage();
  final status = await readInitialAuthStatus(storage);

  runApp(
    ProviderScope(
      // Riverpod 3 mặc định tự thử lại provider lỗi; màn hình phải hiện lỗi
      // ngay và để người dùng bấm "Thử lại"
      retry: (retryCount, error) => null,
      overrides: [
        authStorageProvider.overrideWithValue(storage),
        initialAuthStatusProvider.overrideWithValue(status),
      ],
      child: const SayRemindApp(),
    ),
  );
}
