// Bản xem thử trên trình duyệt để test giao diện, không phải sản phẩm.
// Chạy app thật (router, theme, màn hình), chỉ thay phần chạm máy và mạng.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayremind/app.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/google_auth/google_auth_providers.dart';
import 'package:sayremind/services/api_client.dart';

import 'fake_api_adapter.dart';
import 'fake_auth_storage.dart';
import 'fake_google_auth_client.dart';
import 'preview_options.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final options = PreviewOptions.fromUri(Uri.base);

  runApp(
    ProviderScope(
      // Giống lib/main.dart: provider lỗi thì hiện lỗi ngay
      retry: (retryCount, error) => null,
      overrides: [
        authStorageProvider.overrideWithValue(
          MemoryAuthStorage(signedIn: options.signedIn),
        ),
        initialAuthStatusProvider.overrideWithValue(
          options.signedIn ? AuthStatus.signedIn : AuthStatus.signedOut,
        ),
        googleAuthClientProvider.overrideWithValue(
          PreviewGoogleAuthClient(fails: options.loginFails),
        ),
        apiClientProvider.overrideWith(
          (ref) => ApiClient(
            storage: ref.watch(authStorageProvider),
            onSignedOut: () =>
                ref.read(authStatusProvider.notifier).markSignedOut(),
            // Tên miền không tồn tại: lỡ quên adapter cũng không gọi ra ngoài
            baseUrl: 'https://preview.invalid/api',
            adapter: PreviewApiAdapter(options.state),
          ),
        ),
      ],
      child: const SayRemindApp(),
    ),
  );
}
