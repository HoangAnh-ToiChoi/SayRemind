import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'user_profile.dart';

/// Cất hồ sơ để mở app lúc mất mạng vẫn có tên. Là interface để test và bản
/// xem thử dùng bản trong bộ nhớ.
abstract interface class ProfileStore {
  Future<UserProfile?> read();
  Future<void> write(UserProfile profile);
  Future<void> clear();
}

class SecureProfileStore implements ProfileStore {
  const SecureProfileStore([this._storage = const FlutterSecureStorage()]);

  static const storageKey = 'user_profile';

  final FlutterSecureStorage _storage;

  // Hồ sơ chỉ để hiển thị: đọc, ghi hỏng thì thôi, không được chặn đăng nhập
  @override
  Future<UserProfile?> read() async {
    try {
      final raw = await _storage.read(key: storageKey);
      return raw == null ? null : UserProfile.fromJson(jsonDecode(raw));
    } on Exception catch (error) {
      debugPrint('Không đọc được hồ sơ: ${error.runtimeType}');
      return null;
    }
  }

  @override
  Future<void> write(UserProfile profile) async {
    try {
      await _storage.write(
        key: storageKey,
        value: jsonEncode(profile.toJson()),
      );
    } on Exception catch (error) {
      debugPrint('Không lưu được hồ sơ: ${error.runtimeType}');
    }
  }

  // Xóa hỏng thì ném tiếp: bước dọn máy tự ghi log
  @override
  Future<void> clear() => _storage.delete(key: storageKey);
}
