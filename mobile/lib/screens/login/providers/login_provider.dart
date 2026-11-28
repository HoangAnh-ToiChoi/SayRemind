import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth_storage/auth_providers.dart';
import '../../../core/google_auth/google_auth_providers.dart';
import '../../../services/auth_service.dart';

final loginProvider = AsyncNotifierProvider.autoDispose<LoginNotifier, void>(
  LoginNotifier.new,
);

/// Trạng thái nút đăng nhập: rảnh, đang chạy, hoặc lỗi.
class LoginNotifier extends AsyncNotifier<void> {
  @override
  void build() {}

  Future<void> signIn() async {
    if (state.isLoading) return;
    state = const AsyncLoading();

    final google = ref.read(googleAuthClientProvider);
    final service = ref.read(authServiceProvider);
    final storage = ref.read(authStorageProvider);
    final auth = ref.read(authStatusProvider.notifier);

    final result = await AsyncValue.guard<void>(() async {
      final idToken = await google.requestIdToken();
      // Người dùng tự hủy: quay về như chưa bấm
      if (idToken == null) return;
      await storage.save(await service.loginWithGoogle(idToken));
      // Router thấy đã đăng nhập thì tự chuyển về Routes.home
      auth.markSignedIn();
    }, (error) => error is Exception);

    if (ref.mounted) state = result;
  }
}
