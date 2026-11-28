import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth_storage/auth_providers.dart';
import '../../../core/google_auth/google_auth_providers.dart';
import '../../../core/local_db/local_db_providers.dart';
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
    final cache = ref.read(reminderCacheProvider);

    final result = await AsyncValue.guard<void>(() async {
      final idToken = await google.requestIdToken();
      // Người dùng tự hủy: quay về như chưa bấm
      if (idToken == null) return;
      final tokens = await service.loginWithGoogle(idToken);
      // Xóa trước khi vào phiên mới, phòng lần đăng xuất trước chưa xóa được
      await cache.clear();
      await storage.save(tokens);
      // Router thấy đã đăng nhập thì tự chuyển về Routes.home
      auth.markSignedIn();
    }, (error) => error is Exception);

    if (ref.mounted) state = result;
  }
}
