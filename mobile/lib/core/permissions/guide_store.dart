import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Nhớ trên máy là đã xem hướng dẫn quyền.
abstract interface class GuideStore {
  Future<bool> isSeen();
  Future<void> markSeen();
}

const _key = 'permissions_guide_seen';

// Mượn kho đã có sẵn để không thêm thư viện lưu cài đặt
class SecureGuideStore implements GuideStore {
  const SecureGuideStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  @override
  Future<bool> isSeen() async {
    try {
      return await _storage.read(key: _key) != null;
    } on PlatformException catch (error) {
      // Kho hỏng thì thôi, đừng bắt người dùng xem lại mỗi lần mở app
      debugPrint('Không đọc được cờ hướng dẫn: ${error.code}');
      return true;
    }
  }

  @override
  Future<void> markSeen() async {
    try {
      await _storage.write(key: _key, value: '1');
    } on PlatformException catch (error) {
      debugPrint('Không lưu được cờ hướng dẫn: ${error.code}');
    }
  }
}
