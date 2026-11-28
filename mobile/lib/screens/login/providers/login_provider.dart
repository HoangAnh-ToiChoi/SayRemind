import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth_storage/auth_providers.dart';
import '../../../core/auth_storage/auth_storage.dart';
import '../../../core/google_auth/google_auth_providers.dart';
import '../../../core/profile/profile_providers.dart';
import '../../../core/session/local_data_wiper.dart';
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
    final profiles = ref.read(profileStoreProvider);
    final auth = ref.read(authStatusProvider.notifier);
    final wipe = ref.read(localDataWiperProvider);

    final result = await AsyncValue.guard<void>(() async {
      final idToken = await google.requestIdToken();
      // Người dùng tự hủy: quay về như chưa bấm
      if (idToken == null) return;
      final login = await service.loginWithGoogle(idToken);
      // Dữ liệu trên máy của người khác, hoặc không rõ của ai: xóa trước khi
      // vào phiên mới. Đúng chủ thì giữ để gửi tiếp hàng chờ
      if (await storage.readOwner() != login.userId ||
          await storage.readPending() == PendingCleanup.wipe) {
        await wipe();
      }
      // Vào phiên mới được nghĩa là lần xóa tài khoản trước đó không thành
      await storage.savePending(PendingCleanup.none);
      await storage.saveOwner(login.userId);
      await storage.save(login.tokens);
      final profile = login.profile;
      if (profile != null) await profiles.write(profile);
      // Router thấy đã đăng nhập thì tự chuyển về Routes.home
      auth.markSignedIn();
    }, (error) => error is Exception);

    if (ref.mounted) state = result;
  }
}
