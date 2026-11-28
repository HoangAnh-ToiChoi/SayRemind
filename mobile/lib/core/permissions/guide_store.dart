import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Nhớ trên máy là đã xem hướng dẫn quyền và hướng dẫn cách dùng.
abstract interface class GuideStore {
  Future<bool> isSeen();
  Future<void> markSeen();
  Future<bool> isUsageSeen();
  Future<void> markUsageSeen();
}

const _permissionsKey = 'permissions_guide_seen';
const _usageKey = 'usage_guide_seen';

// Mượn kho đã có sẵn để không thêm thư viện lưu cài đặt
class SecureGuideStore implements GuideStore {
  const SecureGuideStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  @override
  Future<bool> isSeen() => _has(_permissionsKey);

  @override
  Future<void> markSeen() => _mark(_permissionsKey);

  @override
  Future<bool> isUsageSeen() => _has(_usageKey);

  @override
  Future<void> markUsageSeen() => _mark(_usageKey);

  Future<bool> _has(String key) async {
    try {
      return await _storage.read(key: key) != null;
    } on PlatformException catch (error) {
      // Kho hỏng thì thôi, đừng bắt người dùng xem lại mỗi lần mở app
      debugPrint('Không đọc được cờ hướng dẫn: ${error.code}');
      return true;
    }
  }

  Future<void> _mark(String key) async {
    try {
      await _storage.write(key: key, value: '1');
    } on PlatformException catch (error) {
      debugPrint('Không lưu được cờ hướng dẫn: ${error.code}');
    }
  }
}
