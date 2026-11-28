import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/api_exception.dart';
import '../../services/auth_service.dart';
import '../auth_storage/auth_providers.dart';
import '../local_db/local_db_providers.dart';
import 'profile_store.dart';
import 'user_profile.dart';

final profileStoreProvider = Provider<ProfileStore>(
  (ref) => const SecureProfileStore(),
);

/// Cách tải ảnh đại diện (từ máy chủ của Google). Test và bản xem thử thay bằng
/// ảnh giả.
final avatarImageProvider = Provider<ImageProvider Function(String url)>(
  (ref) => NetworkImage.new,
);

/// Hồ sơ đang đăng nhập; null khi chưa biết. Máy đăng nhập từ bản app cũ chưa
/// có bản cất sẵn thì hỏi server một lần.
final userProfileProvider = FutureProvider.autoDispose<UserProfile?>((
  ref,
) async {
  final signedIn = ref.watch(authStatusProvider) == AuthStatus.signedIn;
  final store = ref.watch(profileStoreProvider);
  final service = ref.watch(authServiceProvider);
  final cache = ref.watch(reminderCacheProvider);
  if (!signedIn) return null;
  final generation = cache.generation;
  final saved = await store.read();
  if (saved != null) return saved;
  try {
    final fetched = await service.me();
    // Đăng xuất trong lúc chờ thì không được ghi lại hồ sơ vừa xóa
    if (!ref.mounted || cache.generation != generation) return null;
    if (fetched != null) await store.write(fetched);
    return fetched;
  } on ApiException catch (error) {
    debugPrint('Chưa lấy được hồ sơ: ${error.code}');
    return null;
  }
});
